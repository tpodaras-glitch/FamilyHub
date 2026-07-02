import * as admin from "firebase-admin";
import * as functions from "firebase-functions/v1";

admin.initializeApp();

const db = admin.firestore();

interface MemberState {
  currentPlaceId?: string | null;
  currentPlaceName?: string | null;
  displayName?: string;
  familyId?: string;
  latitude?: number;
  longitude?: number;
}

interface Place {
  id: string;
  name: string;
  latitude: number;
  longitude: number;
  radius: number;
  familyId: string;
  arrivalAlerts?: boolean;
  departureAlerts?: boolean;
}

export const onMemberLocationUpdate = functions.firestore
  .document("members/{memberId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data() as MemberState;
    const after = change.after.data() as MemberState;
    const memberId = context.params.memberId as string;

    if (!after.familyId || after.latitude == null || after.longitude == null) {
      return;
    }

    const previousPlaceId = before.currentPlaceId ?? null;
    const currentPlaceId = after.currentPlaceId ?? null;

    if (previousPlaceId === currentPlaceId) {
      return;
    }

    const placesSnapshot = await db
      .collection("places")
      .where("familyId", "==", after.familyId)
      .get();

    const places = placesSnapshot.docs.map((doc) => ({
      id: doc.id,
      ...(doc.data() as Omit<Place, "id">),
    }));

    const memberName = after.displayName ?? "Family member";
    const alertsRef = db.collection("alerts");

    if (currentPlaceId && currentPlaceId !== previousPlaceId) {
      const place = places.find((p) => p.id === currentPlaceId);
      if (place?.arrivalAlerts !== false) {
        await alertsRef.add({
          familyId: after.familyId,
          memberId,
          memberName,
          type: "arrival",
          message: `${memberName} arrived at ${place?.name ?? "a saved place"}`,
          placeId: currentPlaceId,
          placeName: place?.name ?? after.currentPlaceName,
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
          read: false,
        });
      }
    }

    if (previousPlaceId && previousPlaceId !== currentPlaceId) {
      const place = places.find((p) => p.id === previousPlaceId);
      if (place?.departureAlerts !== false) {
        await alertsRef.add({
          familyId: after.familyId,
          memberId,
          memberName,
          type: "departure",
          message: `${memberName} left ${place?.name ?? "a saved place"}`,
          placeId: previousPlaceId,
          placeName: place?.name,
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
          read: false,
        });
      }
    }
  });

export const onAlertCreatedPush = functions.firestore
  .document("alerts/{alertId}")
  .onCreate(async (snap, context) => {
    const alert = snap.data();
    if (!alert?.familyId || !alert?.memberId) return;

    const membersSnapshot = await db
      .collection("members")
      .where("familyId", "==", alert.familyId)
      .get();

    const tokens = membersSnapshot.docs
      .filter((doc) => doc.id !== alert.memberId)
      .map((doc) => doc.data().fcmToken as string | undefined)
      .filter((token): token is string => Boolean(token));

    if (tokens.length === 0) return;

    const isSos = alert.type === "sos";
    const title = isSos ? "SOS Alert" : "FamilyHub";
    const body = (alert.message as string) ?? "New family alert";

    const response = await admin.messaging().sendEachForMulticast({
      tokens,
      notification: { title, body },
      data: {
        type: (alert.type as string) ?? "alert",
        alertId: context.params.alertId as string,
        memberId: alert.memberId as string,
      },
      android: {
        priority: "high",
        notification: {
          channelId: isSos ? "sos_alerts" : "family_alerts",
          priority: "max",
          defaultVibrateTimings: true,
          visibility: "public",
        },
      },
      apns: {
        headers: {
          "apns-priority": "10",
        },
        payload: {
          aps: {
            alert: { title, body },
            sound: "default",
            badge: 1,
          },
        },
      },
    });

    functions.logger.info("Push sent", {
      success: response.successCount,
      failure: response.failureCount,
      type: alert.type,
    });
  });

export const cleanupOldLocationHistory = functions.pubsub
  .schedule("every 24 hours")
  .onRun(async () => {
    const familiesSnapshot = await db.collection("families").get();

    for (const familyDoc of familiesSnapshot.docs) {
      const retentionDays =
        (familyDoc.data().locationRetentionDays as number) ?? 30;
      const cutoff = admin.firestore.Timestamp.fromDate(
        new Date(Date.now() - retentionDays * 24 * 60 * 60 * 1000),
      );

      const oldPoints = await db
        .collection("locationHistory")
        .where("familyId", "==", familyDoc.id)
        .where("timestamp", "<", cutoff)
        .limit(500)
        .get();

      const batch = db.batch();
      oldPoints.docs.forEach((doc) => batch.delete(doc.ref));
      await batch.commit();
    }
  });

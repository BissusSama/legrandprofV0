import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();

const db = admin.firestore();

/**
 * onUserCreate:
 * - Crée users/{uid} avec role='famille' par défaut
 * - Met un custom claim {role} (optionnel, utile si tu veux utiliser request.auth.token.role)
 */
export const onUserCreate = functions.auth.user().onCreate(async (user) => {
  const uid = user.uid;
  const role = "famille"; // par défaut. On pourra promouvoir ensuite.

  const doc = {
    role,
    email: user.email || null,
    displayName: user.displayName || null,
    phone: user.phoneNumber || null,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  try {
    await db.collection("users").doc(uid).set(doc);
  } catch (err) {
    console.error("Error writing users doc for", uid, err);
    // ne pas throw : on veut que la fonction termine proprement
  }

  // Optionnel : définir custom claim. Utile si tu veux baser rules sur request.auth.token.role
  try {
    await admin.auth().setCustomUserClaims(uid, { role });
  } catch (err) {
    console.warn("Could not set custom claims for", uid, err);
  }

  return null;
});

/**
 * promoteUser (callable):
 * - Permet à un admin d'attribuer un role (ex: 'prof', 'admin', 'finance').
 * - Vérifie que l'appelant est admin via users/{callerUid}.role OR token.role
 */
export const promoteUser = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Vous devez être connecté.");
  }

  const callerUid = context.auth.uid!;
  // Try read role from token first, fallback to users doc
  const callerRoleFromToken = context.auth.token?.role;
  let callerRole = callerRoleFromToken;
  if (!callerRole) {
    const callerDoc = await db.collection("users").doc(callerUid).get();
    callerRole = callerDoc.exists ? callerDoc.data()?.role : null;
  }

  if (callerRole !== "admin") {
    throw new functions.https.HttpsError("permission-denied", "Seul un admin peut promouvoir un utilisateur.");
  }

  const { uid, role } = data as { uid?: string; role?: string };
  if (!uid || !role) {
    throw new functions.https.HttpsError("invalid-argument", "Il faut fournir uid et role.");
  }

  // Validate role allowed
  const allowedRoles = ["famille", "prof", "admin", "conseiller", "finance"];
  if (!allowedRoles.includes(role)) {
    throw new functions.https.HttpsError("invalid-argument", "Role non autorisé.");
  }

  try {
    // Set custom claim (optionnel mais recommandé)
    await admin.auth().setCustomUserClaims(uid, { role });
    // Update users document
    await db.collection("users").doc(uid).set({ role }, { merge: true });
    return { success: true };
  } catch (err) {
    console.error("promoteUser error:", err);
    throw new functions.https.HttpsError("internal", "Erreur interne lors de la promotion.");
  }
});

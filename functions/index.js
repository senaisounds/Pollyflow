/**
 * Cloud Functions for Polyflow Gamification
 * 
 * To deploy:
 * 1. Initialize Firebase in this directory: firebase init functions
 * 2. Replace this file content with the generated index.js (or ts)
 * 3. Deploy: firebase deploy --only functions
 */

const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

const db = admin.firestore();

// Trigger: When a Quest is completed (assuming a 'quests_log' collection or similar)
exports.onQuestCompleted = functions.firestore
  .document("users/{userId}/quest_logs/{logId}")
  .onCreate(async (snap, context) => {
    const userId = context.params.userId;
    const questData = snap.data();
    const pointsEarned = questData.points || 10;

    const userRef = db.collection("users").doc(userId);

    // Run transaction to update points and check for level up/streak
    return db.runTransaction(async (t) => {
      const userDoc = await t.get(userRef);
      if (!userDoc.exists) {
        throw new Error("User does not exist!");
      }

      const userData = userDoc.data();
      const newTotalPoints = (userData.totalPoints || 0) + pointsEarned;
      
      // Streak logic: simple check if last activity was yesterday
      // (This is simplified; real logic needs date diffing)
      const lastActive = userData.lastActive ? userData.lastActive.toDate() : new Date(0);
      const now = new Date();
      const diffTime = Math.abs(now - lastActive);
      const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24)); 
      
      let newStreak = userData.currentStreak || 0;
      if (diffDays === 1) {
        newStreak += 1;
      } else if (diffDays > 1) {
        newStreak = 1; // Reset streak
      }
      
      t.update(userRef, {
        totalPoints: newTotalPoints,
        currentStreak: newStreak,
        lastActive: admin.firestore.FieldValue.serverTimestamp(),
      });
      
      // Badge Check: "Novice Explorer" for 100 points
      if (newTotalPoints >= 100 && !userData.badges?.includes("badge_novice")) {
        // Add badge to 'unlockedBadgeIds'
        t.update(userRef, {
          unlockedBadgeIds: admin.firestore.FieldValue.arrayUnion("badge_novice")
        });
      }
    });
  });

// Trigger: Daily check for streak resets (Scheduled Function)
// Requires Blaze plan
exports.checkStreaks = functions.pubsub.schedule('every 24 hours').onRun(async (context) => {
    const usersSnapshot = await db.collection('users').get();
    
    // Batch updates would be better for scale
    const batch = db.batch();
    
    usersSnapshot.forEach(doc => {
        const userData = doc.data();
        // Logic to check if they missed a day would go here
        // If missed, set streak to 0
    });
    
    // await batch.commit();
    return null;
});


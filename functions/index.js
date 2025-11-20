const functions = require('firebase-functions');
const admin = require('firebase-admin');
const crypto = require('crypto');

admin.initializeApp();

const db = admin.firestore();

// Generate unique invite link
exports.generateInviteLink = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const { institutionId, role } = data;
  
  if (!institutionId || !role) {
    throw new functions.https.HttpsError('invalid-argument', 'Missing required parameters');
  }

  // Verify user is admin
  const institutionDoc = await db.collection('institutions').doc(institutionId).get();
  if (!institutionDoc.exists || institutionDoc.data().adminId !== context.auth.uid) {
    throw new functions.https.HttpsError('permission-denied', 'Only admin can generate invite links');
  }

  // Generate unique token
  const token = crypto.randomBytes(32).toString('hex');
  const inviteLink = `edupulse://invite/${token}`;

  // Store in Firestore
  await db.collection('inviteLinks').doc(token).set({
    institutionId,
    role,
    createdBy: context.auth.uid,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    used: false,
    expiresAt: admin.firestore.Timestamp.fromDate(
      new Date(Date.now() + 30 * 24 * 60 * 60 * 1000) // 30 days
    ),
  });

  return { inviteLink };
});

// Validate invite link
exports.validateInviteLink = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const { inviteLink, role } = data;
  
  if (!inviteLink || !role) {
    throw new functions.https.HttpsError('invalid-argument', 'Missing required parameters');
  }

  // Extract token from link
  const token = inviteLink.split('/').pop();
  
  const linkDoc = await db.collection('inviteLinks').doc(token).get();
  
  if (!linkDoc.exists) {
    return { valid: false, reason: 'Invalid invite link' };
  }

  const linkData = linkDoc.data();
  
  // Check if already used
  if (linkData.used) {
    return { valid: false, reason: 'Invite link already used' };
  }

  // Check if expired
  if (linkData.expiresAt.toDate() < new Date()) {
    return { valid: false, reason: 'Invite link expired' };
  }

  // Check role match
  if (linkData.role !== role) {
    return { valid: false, reason: 'Role mismatch' };
  }

  return {
    valid: true,
    institutionId: linkData.institutionId,
  };
});

// Check geofence
exports.checkGeofence = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const { latitude, longitude, geofenceLat, geofenceLon, radius } = data;
  
  // Calculate distance (Haversine formula)
  const R = 6371e3; // Earth radius in meters
  const φ1 = latitude * Math.PI / 180;
  const φ2 = geofenceLat * Math.PI / 180;
  const Δφ = (geofenceLat - latitude) * Math.PI / 180;
  const Δλ = (geofenceLon - longitude) * Math.PI / 180;

  const a = Math.sin(Δφ/2) * Math.sin(Δφ/2) +
            Math.cos(φ1) * Math.cos(φ2) *
            Math.sin(Δλ/2) * Math.sin(Δλ/2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
  const distance = R * c;

  return {
    withinGeofence: distance <= radius,
    distance: distance,
  };
});

// Trigger attendance notification
exports.triggerAttendanceNotification = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const { sessionId, classId, latitude, longitude, radius } = data;
  
  // Get all students in the class
  const [branch, year, section] = classId.split('-');
  const studentsSnapshot = await db.collection('students')
    .where('branch', '==', branch)
    .where('year', '==', year)
    .where('section', '==', section)
    .get();

  // Get FCM tokens and check geofence for each student
  const messages = [];
  
  for (const studentDoc of studentsSnapshot.docs) {
    const student = studentDoc.data();
    
    // Get student's FCM token
    const userDoc = await db.collection('users').doc(student.id).get();
    const fcmToken = userDoc.data()?.fcmToken;
    
    if (!fcmToken) continue;

    // Check if student is within geofence (simplified - in production, use actual location)
    // For now, send notification to all students
    messages.push({
      token: fcmToken,
      notification: {
        title: 'Attendance Session Started',
        body: 'Please mark your attendance now',
      },
      data: {
        type: 'attendance',
        sessionId: sessionId,
        classId: classId,
        latitude: latitude.toString(),
        longitude: longitude.toString(),
        radius: radius.toString(),
      },
    });
  }

  // Send notifications in batches
  if (messages.length > 0) {
    await admin.messaging().sendAll(messages);
  }

  return { sent: messages.length };
});


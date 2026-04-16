import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart';
import 'package:nouri_app/models/meal_model.dart';
import '../models/user_model.dart';
import 'notification_access_token.dart';

class APIs {
  // for authentication
  static FirebaseAuth get auth => FirebaseAuth.instance;

  // for accessing cloud firestore database
  static FirebaseFirestore firestore = FirebaseFirestore.instance;

  // for accessing firebase storage
  static FirebaseStorage storage = FirebaseStorage.instance;

  // for storing self information
  static NouriUser me = NouriUser(
      id: user.uid,
      name: user.displayName.toString(),
      email: user.email .toString(),
      password: '',
      bio: '',
      image: user.photoURL.toString(),
      recipesCount: 0,
      followingCount: 0,
      followersCount: 0,
      createdAt: '',
      isOnline: false,
      lastActive: '',
      pushToken: '');

  // to return current user
  static User get user => auth.currentUser!;

  // for accessing firebase messaging (Push Notification)
  static FirebaseMessaging fMessaging = FirebaseMessaging.instance;

  // for getting firebase messaging token
  static Future<void> getFirebaseMessagingToken() async {
    await fMessaging.requestPermission();

    await fMessaging.getToken().then((t) {
      if (t != null) {
        me.pushToken = t;
        log('Push Token: $t');
      }
    });


   // for handling foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log('Got a message whilst in the foreground!');
      log('Message data: ${message.data}');

      if (message.notification != null) {
        log('Message also contained a notification: ${message.notification}');
      }
    });
  }
  static Future<void> FirebaseMessagingToken() async {
    await firestore.collection('users').doc(user.uid).get().then((user) async {
      if (user.exists) {
        me = NouriUser.fromJson(user.data()!);
        await getFirebaseMessagingToken();

        //for setting user status to active
        APIs.updateActiveStatus(true);
        log('My Data: ${user.data()}');
      }
    });
  }
  // for sending push notification (Updated Codes)
  // static Future<void> sendPushNotification(
  //     ChatUser chatUser, String msg) async {
  //   try {
  //     final body = {
  //       "message": {
  //         "token": chatUser.pushToken,
  //         "notification": {
  //           "title": me.name, //our name should be send
  //           "body": msg,
  //         },
  //         "android": {
  //          "priority": "high",

  //          "notification": {
  //             "channel_id": "chats",
  //           }
  //         },
  //         "data": {
  //           "type": "chat",
  //           "customKey": "customValue"
  //         }
  //       }
  //     };

  //     // Firebase Project > Project Settings > General Tab > Project ID
  //     const projectID = 'emotex-10fd6';

  //     // get firebase admin token
  //     final bearerToken = await NotificationAccessToken.getToken;

  //     print('bearerToken: $bearerToken');

  //     // handle null token
  //     if (bearerToken == null) return;

  //     var res = await post(
  //       Uri.parse(
  //           'https://fcm.googleapis.com/v1/projects/$projectID/messages:send'),
  //       headers: {
  //         HttpHeaders.contentTypeHeader: 'application/json',
  //         HttpHeaders.authorizationHeader: 'Bearer $bearerToken'
  //       },
  //       body: jsonEncode(body),
  //     );

  //     print('Response status: ${res.statusCode}');
  //     print('Response body: ${res.body}');
  //   } catch (e) {
  //     print('\nsendPushNotificationE: $e');
  //   }
  // }

  // for checking if user exists or not?
  static Future<bool> userExistsV2() async {
    final querySnapshot = await firestore
        .collection('users')
        .where('number', isEqualTo: user.phoneNumber)
        .get();

    log('Query result: ${querySnapshot.docs.map((doc) => doc.data())}');

    return querySnapshot.docs.isNotEmpty;
  }

  static Future<bool> userExists() async {
    return (await firestore.collection('users').doc(user.uid).get()).exists;
  }


  // for adding an chat user for our conversation
  static Future<bool> addChatUser(String number) async {
    final data = await firestore
        .collection('users')
        .where('number', isEqualTo: number)
        .get();

    log('data: ${data.docs}');

    if (data.docs.isNotEmpty && data.docs.first.id != user.uid) {
      //user exists

      log('user exists: ${data.docs.first.data()}');

      firestore
          .collection('users')
          .doc(user.uid)
          .collection('my_users')
          .doc(data.docs.first.id)
          .set({});

      return true;
    } else {
      //user doesn't exists

      return false;
    }
  }
  static Stream<List<NouriUser>> getAllUsers() {
    return firestore
        .collection('users')
        .where('id', isNotEqualTo: user.uid)  // Excluding current user
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        log('User Found: ${doc.data()}'); // Log user data
        return NouriUser.fromJson(doc.data());
      }).toList();
    });
  }


  // for getting current user info
  static Future<void> getSelfInfo() async {
    await firestore.collection('users').doc(user.uid).get().then((user) async {
      if (user.exists) {
        me = NouriUser.fromJson(user.data()!);
        await getFirebaseMessagingToken();

        //for setting user status to active
        APIs.updateActiveStatus(true);
        log('My Data: ${user.data()}');
      } else {
        await createUser().then((value) => getSelfInfo());
      }
    });
  }

  // for creating a new user
  static Future<void> createUser() async {
    final time = DateTime.now().millisecondsSinceEpoch.toString();

    final chatUser = NouriUser(
        id: user.uid,
        name: user.displayName.toString(),
        email: user.email .toString(),
        password: '',
        bio: '',
        image: user.photoURL.toString(),
        recipesCount: 0,
        followingCount: 0,
        followersCount: 0,
        createdAt: time,
        isOnline: false,
        lastActive: time,
        pushToken: '');

    return await firestore
        .collection('users')
        .doc(user.uid)
        .set(chatUser.toJson());
  }

  // for getting id's of known users from firestore database
  static Stream<QuerySnapshot<Map<String, dynamic>>> getMyUsersId() {
    return firestore
        .collection('users')
        .doc(user.uid)
        .collection('my_users')
        .snapshots();
  }

  // for getting all users from firestore database
  // static Stream<QuerySnapshot<Map<String, dynamic>>> getAllUsers(
  //     List<String> userIds) {
  //   log('\nUserIds: $userIds');
  //
  //   return firestore
  //       .collection('users')
  //       .where('id',
  //           whereIn: userIds.isEmpty
  //               ? ['']
  //               : userIds) //because empty list throws an error
  //       // .where('id', isNotEqualTo: user.uid)
  //       .snapshots();
  // }

  
  // for updating user information
  static Future<void> updateUserInfo() async {
    await firestore.collection('users').doc(user.uid).update({
      'name': me.name,
      'email': me.email,
    });
  }

  // update profile picture of user
  static Future<void> updateProfilePicture(File file) async {
    //getting image file extension
    final ext = file.path.split('.').last;
    log('Extension: $ext');

    //storage file ref with path
    final ref = storage.ref().child('profile_pictures/${user.uid}.$ext');

    //uploading image
    await ref
        .putFile(file, SettableMetadata(contentType: 'image/$ext'))
        .then((p0) {
      log('Data Transferred: ${p0.bytesTransferred / 1000} kb');
    });

    //updating image in firestore database
    me.image = await ref.getDownloadURL();
    await firestore
        .collection('users')
        .doc(user.uid)
        .update({'image': me.image});
  }

  // for getting specific user info
  static Stream<QuerySnapshot<Map<String, dynamic>>> getUserInfo(
      NouriUser nouriUser) {
    return firestore
        .collection('users')
        .where('id', isEqualTo: nouriUser.id)
        .snapshots();
  }

  // update online or last active status of user
  static Future<void> updateActiveStatus(bool isOnline) async {
    firestore.collection('users').doc(user.uid).update({
      'is_online': isOnline,
      'last_active': DateTime.now().millisecondsSinceEpoch.toString(),
      'push_token': me.pushToken,
    });
  }

  // =========================================================================
  //                          FOLLOW / UNFOLLOW LOGIC
  // =========================================================================

  /// Follows a user:
  /// 1. Adds target to my 'following' collection.
  /// 2. Adds me to target's 'followers' collection.
  /// 3. Increments my 'followingCount'.
  /// 4. Increments target's 'followersCount'.
  static Future<void> followUser(NouriUser targetUser) async {
    // Prevent following yourself
    if (targetUser.id == user.uid) {
      log("Cannot follow yourself");
      return;
    }

    final batch = firestore.batch();
    final myId = user.uid;
    final targetId = targetUser.id;

    // References
    final myUserRef = firestore.collection('users').doc(myId);
    final targetUserRef = firestore.collection('users').doc(targetId);
    
    final myFollowingDoc = myUserRef.collection('following').doc(targetId);
    final targetFollowerDoc = targetUserRef.collection('followers').doc(myId);

    // 1. Check if already following to prevent double counting (Optional but recommended)
    // For efficiency/simplicity requested, we proceed with the set & increment. 
    // Firestore 'set' is idempotent, but 'increment' is not. 
    // Ideally, UI checks state, but here is the logic:
    
    // A. Add relationships
    batch.set(myFollowingDoc, {'created_at': DateTime.now().millisecondsSinceEpoch});
    batch.set(targetFollowerDoc, {'created_at': DateTime.now().millisecondsSinceEpoch});

    // B. Increment Counts
    batch.update(myUserRef, {'following_count': FieldValue.increment(1)});
    batch.update(targetUserRef, {'followers_count': FieldValue.increment(1)});

    try {
      await batch.commit();
      log('Successfully followed ${targetUser.name}');
      
      // Update local 'me' data to reflect change immediately in UI if needed
      me.followingCount += 1; 
    } catch (e) {
      log('Error following user: $e');
    }
  }

  /// Check if I am already following a specific user
  static Future<bool> isFollowing(String targetUserId) async {
    final doc = await firestore
        .collection('users')
        .doc(user.uid)
        .collection('following')
        .doc(targetUserId)
        .get();
    return doc.exists;
  }
 // 🆕 Function to update ONLY Name and Bio
  static Future<void> editUserProfile(String newName, String newBio) async {
    try {
      // 1. Update Firestore
      await firestore.collection('users').doc(user.uid).update({
        'name': newName,
        'bio': newBio,
      });

      // 2. Update Local Data (so UI updates instantly without refresh)
      me.name = newName;
      me.bio = newBio;
      
      log('User profile updated successfully!');
    } catch (e) {
      log('Error updating profile: $e');
      throw e; // Throw error so UI knows if it failed
    }
  }
 // 🟢 FEED LOGIC: Get posts from followed users
  // Note: Firestore 'whereIn' is limited to 10 IDs. 
  // For a real app with >10 follows, you'd need a different structure, 
  // but this works for the scope of this project.
  static Stream<List<DailyMeal>> getFeedPosts() async* {
    
    // 1. Get list of users I follow
    final followingSnapshot = await firestore
        .collection('users')
        .doc(user.uid)
        .collection('following')
        .get();

    if (followingSnapshot.docs.isEmpty) {
      yield []; // Return empty list if following no one
      return;
    }

    final followingIds = followingSnapshot.docs.map((doc) => doc.id).toList();
    
    // Add my own ID so I see my posts too (optional, like Insta)
    followingIds.add(user.uid); 

    // 2. Query DailyMeals where user_id is in that list
    // Chunking logic needed if > 10, but keeping simple here
    yield* firestore
        .collection('daily_meals') // Assuming this is where posts/reposts live
        .where('user_id', whereIn: followingIds.take(10).toList()) 
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return DailyMeal.fromJson(doc.data());
          }).toList();
        });
  }
  
  // Helper to get User Details by ID (for the feed header avatar/name)
  static Future<NouriUser?> getUserById(String id) async {
    final doc = await firestore.collection('users').doc(id).get();
    if (doc.exists) {
      return NouriUser.fromJson(doc.data()!);
    }
    return null;
  }


  
 }

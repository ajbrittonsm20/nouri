// import 'dart:developer';

// import 'package:googleapis_auth/auth_io.dart';

// class NotificationAccessToken {
//   static String? _token;

//   //to generate token only once for an app run
//   static Future<String?> get getToken async => _token ?? await _getAccessToken();

//   // to get admin bearer token
//   static Future<String?> _getAccessToken() async {
//     try {
//       const fMessagingScope =
//           'https://www.googleapis.com/auth/firebase.messaging';

//       final client = await clientViaServiceAccount(
//         // To get Admin Json File: Go to Firebase > Project Settings > Service Accounts
//         // > Click on 'Generate new private key' Btn & Json file will be downloaded

//         // Paste Your Generated Json File Content
//         ServiceAccountCredentials.fromJson({
//           "type": "service_account",
//           "project_id": "emotex-10fd6",
//           "private_key_id": "fcc6aaee2d11c716190ccdc669687e9bc62e01a7",
//           "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQDbfNUcwfbjdoy/\n3PhIEsdSK8jkcaH6VUrlJJ/8GZXWAzMmJPyoUYzIYibMzVuBGUFw6nDk7h6RGpX9\n1hkAASjTs6tQcWvw9cQjhp4HoAvOZBHZfFKcrCHRlRwHbM0MFgTymd+dmH7Agyxl\n6VVXwrJ7/fGgqNBKwPOM4CcBSvgA35hakSS708NO8jbhZEziAhbCAPxwusVv9H9Y\n4DoRAwQPAZtBC32yksLXUK1BAA6n8lfAl2AHkmUt1nSMqdOf5h8VM8e1foRJtisF\nyMmV63V+RmblwMwyEit2jdRvHMRBup5z3qochr2v9pZTemeIMAOn7Tk1zFPVKydV\nBmIbW0aTAgMBAAECggEANyi6Dg4Y07U5TgZkRwihGt9yDycXg+fneIqpwhtT8oK/\nWfi1nj9QWBOCmLmLI3iLX6srT/0fpWu/AhnKEpw3/GwMw5ydeeLptdvg3x2zmdzA\nN53szP7dSORmNN988GqgN6+/6MUoJY1RnRL0paeCX3LERJHoNsEi8+ZpJwQGK4GO\ne9YHxrPy8Ge90u7iFMbdUfMxzdGHO1Gwrx8r+9uggF06SHhztJi7fZfLqLInEd6D\nWSgraw1rWIk9T5DrMBx/DM5MixgFoHyYRJL/5JGrC6tiirlJ4PJNTohDVHH1digJ\ndvVS9z3HRjCwOh2QlxBJxdmwaX21VaUYuWIS+9ZwQQKBgQD1SF+zKOliVK8ZEKFI\njV1x6LXrDtb89mXDnycCFZ98sN19ktAKI+/C78DSMlVVR2ghIWLjC/p177bJFNX+\nBpN9U1ctUcoNibnRqo8csfE7ESelWjLUzjZvilRiZFk30EOkEmiIbJiDhkDQK12K\nUw7jOSdCnL4/mCA1U9ZoN2sCAwKBgQDlE+0PBGr1oRg2jNN6J61I2aiEysGKSbtP\nz3yNFOrILxRwKJwRBte4te1oVtp6JWtTQguZoDdfZ5Wdl0CwT09ZhbgGJVYCycZO\n9IabpODGK/yOp4EWSWaQW228VBvWLeu+/UmV2ZNKTCeje32oUa8+HlQ2ZplluiEi\ntdIOoG1MMQKBgA0ugIYeUryIFIjiTeiaQEVY3j3tpDwf+cQTj4MbKmEHGEAhXbDN\n0ZrGS7SAI/nbRotRQgE1qZYg9c/EoONv8wkvK2YyGQu1NRlBc0N1hKNJ/rlyKX0q\nP96qrnJDNlA7jwcIPjnmrCOVWXJWgkZmxEwNzEBWMBs2z7RN9x3OrJ+FAoGAclPT\niB8oUpanwvHdyaVrsmQO2tdmaGIL/fULsE20L1xv0toxqb3EhAcoCV7vgu6R9eeM\naouvlwnXfeMzActTStaV1Vtk5ddWBam8VImhNMZXMcsffcP8UCeRSOChU+9vLM60\nnvkLrZT8Y3cKa6r4zwPL+6qQ/Fg8mVotD+e5JMECgYAfxyDNz0G0VjpiYZvAuaIN\nRN1035dqbarBl/OZkn9iFBrZYZeROipSj5edn3SnWuaUUVrl5eSlbAolHQujq4zl\n/2KvzpdL++bCm0qVz4uPqNWNDEPc4gIF1zXGvB40Zltatvwz6x9RtNymvyPuBttG\nwsN+sGmsmHREEZan4ecqAw==\n-----END PRIVATE KEY-----\n",
//           "client_email": "firebase-adminsdk-fbsvc@emotex-10fd6.iam.gserviceaccount.com",
//           "client_id": "115556782220674603906",
//           "auth_uri": "https://accounts.google.com/o/oauth2/auth",
//           "token_uri": "https://oauth2.googleapis.com/token",
//           "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
//           "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40emotex-10fd6.iam.gserviceaccount.com",
//           "universe_domain": "googleapis.com"

//         }),
//         [fMessagingScope],
//       );

//       _token = client.credentials.accessToken.data;

//       return _token;
//     } catch (e) {
//       log('$e');
//       return null;
//     }
//   }
// }

═══════════════════════════════════════════════════════════════════════════════
🔥 1. INSTALL FLUTTERFIRE CLI & CONFIGURE FIREBASE
═══════════════════════════════════════════════════════════════════════════════

Open your terminal (Command Prompt / PowerShell) and run these commands:

  flutter clean

  flutter doctor

── Install FlutterFire CLI ─────────────────────────────────────────

  dart pub global activate flutterfire_cli

── Install Firebase CLI ────────────────────────────────────────────

  npm install -g firebase-tools

── Login to Firebase ──────────────────────────────────────────────────────────

  firebase login

(This will open a browser – log in with the Google account you used for Firebase.)

── Navigate to your Flutter project folder ─────────────────────────────────────────

  cd (your project path, e.g. C:\Flutter Project\fashion_store_app)

── Configure Firebase for your Flutter project ─────────────────────────────────────────────────────

  flutterfire configure

When asked:
→ Pick your Firebase project: fashion-store-app
→ Choose platforms: use Space to select Android and Web, then Enter
→ Confirm by pressing Enter

This automatically creates:
  ✅ lib/firebase_options.dart (with your actual API keys)
  ✅ android/app/google-services.json (for Android)
  ✅ Updates web/index.html (for web)

═══════════════════════════════════════════════════════════════════════════════
📦 2. INSTALL FLUTTER DEPENDENCIES
═══════════════════════════════════════════════════════════════════════════════

In the same terminal, inside your project folder, run:

  flutter pub get

It will download all the packages we need (Firebase, UI stuff, etc.).

Now test if Firebase is working:

  flutter run

(If you see warnings about `file_picker` – they are harmless and can be ignored.)

═══════════════════════════════════════════════════════════════════════════════
🌐 3. OPTIONAL: CONFIGURE CORS FOR FIREBASE STORAGE (WEB) – FIX PROFILE PICTURE UPLOAD ON WEB (CORS)
═══════════════════════════════════════════════════════════════════════════════

👉 First, try running with the HTML renderer – this usually solves it:

  flutter run -d chrome --web-renderer html

If that still doesn’t work, you need to set CORS manually:

1. Open Google Cloud Shell (cloud.google.com/shell)

2. Create a `cors.json` file with the following content:

   cat > cors.json <<EOF
   [
     {
       "origin": ["*"],
       "method": ["GET", "HEAD", "PUT", "POST", "DELETE"],
       "maxAgeSeconds": 3600
     }
   ]
   EOF

3. Verify the file:

   cat cors.json

4. Apply CORS settings to your Storage bucket (use your actual bucket name):

   gsutil cors set cors.json gs://fashionstoreapp--23da2-0150.firebasestorage.app

That’s it! Now your profile pictures will upload correctly on the web.

═══════════════════════════════════════════════════════════════════════════════
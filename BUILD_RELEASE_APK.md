# Building Release APK for Distribution

This guide will help you build a release APK that can be shared online and installed on Android devices.

## ✅ Pre-Build Checklist

The following issues have been fixed:
- ✅ INTERNET and ACCESS_NETWORK_STATE permissions added
- ✅ Minimum SDK version set to 21 (required for Firebase)
- ✅ MultiDex enabled for large apps
- ✅ ProGuard rules configured for Firebase and HTTP
- ✅ Release signing configuration with debug fallback
- ✅ App label and icon properly configured
- ✅ Build works without keystore (uses debug signing as fallback)

## Step 1: Create a Keystore (One-time setup)

You need to create a keystore file to sign your release APK. **Keep this keystore file safe - you'll need it for all future updates!**

### Option A: Using Command Line (Recommended)

1. Open a terminal/command prompt in the `android` directory
2. Run this command (replace `YOUR_KEYSTORE_PASSWORD` and `YOUR_KEY_PASSWORD` with your own passwords):

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

You'll be prompted to enter:
- **Keystore password**: Choose a strong password (remember this!)
- **Key password**: Use the same password or a different one
- **Your name and organization details**: Fill these in as needed

**Important**: 
- Save the keystore file in the `android` directory
- Remember your passwords - you'll need them for future builds
- Keep the keystore file secure and backed up

### Option B: Using Android Studio

1. Open Android Studio
2. Go to **Build** → **Generate Signed Bundle / APK**
3. Select **APK** and click **Next**
4. Click **Create new...** to create a new keystore
5. Fill in the details and save it in the `android` directory as `upload-keystore.jks`

## Step 2: Configure key.properties

1. Copy the template file:
   ```bash
   copy android\key.properties.template android\key.properties
   ```

2. Edit `android/key.properties` and replace the placeholders:
   ```
   storePassword=YOUR_ACTUAL_KEYSTORE_PASSWORD
   keyPassword=YOUR_ACTUAL_KEY_PASSWORD
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```

   **Important**: The `storeFile` path should be relative to the `android` directory (where key.properties is located).

## Step 3: Build the Release APK

Run this command from the project root directory:

```bash
flutter build apk --release
```

The APK will be generated at:
```
build/app/outputs/flutter-apk/app-release.apk
```

## Step 4: Share Your APK

You can now share the `app-release.apk` file:
- Upload it to Google Drive, Dropbox, or any file sharing service
- Share the download link
- Users can download and install it directly on their Android devices

### Installation Instructions for Users:

1. Download the APK file
2. On their Android device, go to **Settings** → **Security** → Enable **"Install from Unknown Sources"** (or **"Install unknown apps"** on newer Android versions)
3. Open the downloaded APK file
4. Tap **Install**

## Troubleshooting

### If you get "key.properties not found" error:
- Make sure `android/key.properties` exists and has the correct paths
- The `storeFile` path should be relative to `android/app` directory

### If you get signing errors:
- Verify your passwords in `key.properties` are correct
- Make sure the keystore file path is correct
- Ensure the keystore file exists in the `android` directory

### If the APK won't install:
- Make sure users have "Install from Unknown Sources" enabled
- Check that the APK was built with `--release` flag
- Verify the Android version compatibility

## Notes:

- **For production apps**: Consider using App Bundle (AAB) format instead of APK for Google Play Store
- **For testing**: You can use debug signing, but for distribution, always use a release keystore
- **Keep your keystore safe**: If you lose it, you won't be able to update your app on Google Play Store


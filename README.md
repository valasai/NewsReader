# Urdu / Sindhi News-Digest Pipeline & Android Reader App

## 1. Google Drive Service Account Setup
1. Open [Google Cloud Console](https://console.cloud.google.com/) and create or select a project.
2. Enable the **Google Drive API**.
3. Go to **IAM & Admin > Service Accounts**, create a service account, and download its JSON key.
4. Share your Google Drive folder containing newspaper PDFs with the service account's `client_email` (Viewer permission).
5. Copy the Folder ID from the Drive URL (`https://drive.google.com/drive/folders/<FOLDER_ID>`).

## 2. Gemini API Key
1. Open [Google AI Studio](https://aistudio.google.com/).
2. Create an API key and save it for `GEMINI_API_KEY`.

## 3. GitHub Secrets & Variables
In your GitHub repository **Settings > Secrets and variables > Actions**:
- **Secrets**:
  - `GEMINI_API_KEY`: Your Gemini API key.
  - `GOOGLE_SERVICE_ACCOUNT_JSON`: Full contents of the service account JSON file.
  - `GOOGLE_API_KEY` *(optional)*: API key if using a publicly shared Drive folder instead of a service account.
- **Variables**:
  - `GOOGLE_DRIVE_FOLDER_ID`: The Google Drive folder ID.
  - `GEMINI_MODEL` *(optional)*: Defaults to `gemini-2.5-flash`.

## 4. Run the Pipeline Locally
1. Copy `.env.example` to `.env` and fill in your values.
2. Install dependencies and run:
   ```bash
   cd pipeline
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   cd ..
   python -m pipeline.run
   ```
3. Run unit tests:
   ```bash
   cd pipeline && pytest -q
   ```

## 5. Trigger GitHub Actions Manually
1. Go to the **Actions** tab in your GitHub repository.
2. Select **Update News Feed** and click **Run workflow**.

## 6. Configure Feed URL & Fonts (Mobile App)
1. Open `mobile_app/lib/config.dart` and set `feedUrl` to:
   `https://raw.githubusercontent.com/<owner>/<repo>/main/data/articles.json`
2. Download the two fonts from the URLs below, rename them exactly as shown, and place them in `mobile_app/assets/fonts/`:
   - Urdu: **Jameel Noori Nastaleeq Regular** -> `mobile_app/assets/fonts/JameelNooriNastaleeq-Regular.ttf`
     Source: https://urdufonts.net/fonts/jameel-noori-nastaleeq-regular
   - Sindhi: **MB Bhittai** -> `mobile_app/assets/fonts/MBBhittai-Regular.ttf`
     Source: https://bhurgri.com/bhurgri/amar/wp-content/download/fonts/MBBhittai.zip (unzip, keep only the `.ttf`, rename it).

## 7. Release Signing & Build
1. Generate an upload keystore:
   ```bash
   keytool -genkey -v -keystore mobile_app/android/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `mobile_app/android/key.properties` (git-ignored):
   ```properties
   storePassword=<your-store-password>
   keyPassword=<your-key-password>
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```
3. Build the release App Bundle:
   ```bash
   cd mobile_app
   flutter pub get
   flutter build appbundle --release
   ```
   The `.aab` is written to:
   `mobile_app/build/app/outputs/bundle/release/app-release.aab`

## 8. Google Play Console Checklist
- **News declaration**: Complete the News app declaration in App Content, referencing the editorial policy, AI-generated summary disclosure, and source list in the About screen.
- **Data safety form**: Declare that the app collects no personal data.
- **Privacy policy URL**: Host and link your privacy policy URL (matching `AppConfig.privacyPolicyUrl`).

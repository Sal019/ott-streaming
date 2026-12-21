# OttStreaming - Premium OTT Streaming Platform

A professional streaming OTT platform built with Flutter, inspired by Moviebox, Netflix, and Crunchyroll. Features glass morphism UI with liquid glass iPhone style, hero slider, bottom navigation, custom video player, and full API integration.

## Features

- **Premium UI**: Glass morphism, liquid glass iPhone-style design
- **Hero Slider**: Auto-playing featured content carousel
- **Bottom Navigation**: Home / Movies / Anime / Shorts / Search
- **Content Cards**: Posters with ratings, type badges, and genre tags
- **Detail Pages**: Full metadata, cast, seasons, episodes, audio languages
- **Custom Video Player**: Play/pause, seek, volume, fullscreen, subtitles
- **Skeleton Loading**: Shimmer effects during data fetch
- **API Integration**: Connects to your own one-api server (`http://127.0.0.1:3000`)

## Project Structure

```
lib/
  main.dart          - App entry, theme, routing
  api.dart           - API service layer (one-api endpoints)
  models.dart        - Data models (ContentItem, ContentDetail, PlayInfo, etc.)
  providers.dart     - State management (AppProvider)
  screens/           - Home, Detail, Play, Search, Browse screens
  widgets/           - GlassCard, ContentCard, HeroSlider, VideoPlayer, BottomNav
web/                 - Flutter web build output
android/             - Android project (for APK build)
ios/                 - iOS project
```

## API Endpoints Used

- `GET /api/home-sections` - Homepage sections
- `GET /api/home-sections/:opId` - Section items
- `GET /api/browse` - Catalog browse
- `GET /api/search` - Search titles
- `GET /api/app/detail/:id` - Title details
- `GET /api/app/episodes/:id` - Episodes
- `GET /api/app/play/:id` - Playback streams
- `GET /api/subtitle?url=` - Subtitle proxy
- `GET /api/trending` - Trending content
- `GET /api/collections` - Featured collections

## GitHub Pages Hosting (Web)

The `.github/workflows/pages.yml` workflow automatically builds and deploys the Flutter web app to GitHub Pages on every push to `main`/`master`.

### Setup Steps:

1. **Create a GitHub repository** and push this code:
   ```bash
   git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
   git branch -M main
   git push -u origin main
   ```

2. **Enable GitHub Pages** in your repository settings:
   - Go to Settings → Pages
   - Source: GitHub Actions
   - The site will be available at `https://YOUR_USERNAME.github.io/YOUR_REPO/`

3. **Update the base href** in `.github/workflows/pages.yml`:
   - Change `--base-href="/ott_app/"` to `--base-href="/YOUR_REPO_NAME/"`
   - This matches your repository name for correct asset loading

### Local Development

```bash
# Install Flutter SDK (stable channel)
# Then:
flutter pub get
flutter run -d web-server --web-port 5173
```

## Android APK Build

The `.github/workflows/apk.yml` workflow builds a debug APK on every push.

### To Enable APK Builds:

1. Push the code to GitHub (the workflow is already included)
2. Go to the **Actions** tab in your GitHub repository
3. You'll see "Build Android APK" - you can run it manually or it triggers on push
4. Download the APK from the workflow run artifacts

### Requirements for APK Build:

- Flutter SDK installed on the build machine (handled by `subosito/flutter-action`)
- Android SDK (handled by the GitHub Actions Ubuntu runner)
- Signing: Currently builds unsigned debug APK. For release, add signing config to `android/app/build.gradle` and add keystore as GitHub secrets.

## Notes

- The app connects to your local `one-api` server at `http://127.0.0.1:3000` by default
- For production, update `apiBaseUrl` in `lib/api.dart` to your deployed API URL
- Video playback uses the API's proxy URL (`/api/proxy/video?url=...`) for CORS-safe streaming
- Subtitles are fetched via the API's subtitle proxy and rendered as WebVTT

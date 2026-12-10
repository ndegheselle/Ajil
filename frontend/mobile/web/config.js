// Replaced in the image when the container starts, from its API_URL (deploy/docker-entrypoint.d/).
// `flutter run` serves this empty one, and the app falls back to --dart-define=API_URL.
window.runtimeConfig = {};

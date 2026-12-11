{{flutter_js}}
{{flutter_build_config}}

// Offline only (hard rule 1, ADR-065). Build with --no-web-resources-cdn so
// CanvasKit/skwasm come from this site, not www.gstatic.com. Fallback fonts
// (glyphs Roboto lacks) would come from fonts.gstatic.com by default; point
// the engine at a local folder instead. Nothing is shipped there, so a
// missing glyph just draws blank: no request leaves the site.
_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: "assets/fonts/fallback/",
  },
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}},
  },
});

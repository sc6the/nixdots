// Load chrome/userChrome.css (the monochrome, square UI theme)
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
// Dark UI + dark page preference
user_pref("ui.systemUsesDarkTheme", 1);
user_pref("layout.css.prefers-color-scheme.content-override", 0);
// Black new-tab / blank page instead of grey
user_pref("browser.display.background_color.dark", "#000000");

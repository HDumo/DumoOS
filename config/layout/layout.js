// DumoOS panel: a Windows-like taskbar. @STYLE@ is replaced with 10 or 11.
var style = "@STYLE@";

var panel = new Panel;
panel.location = "bottom";
panel.height = 2 * Math.ceil(gridUnit * 2.5 / 2);
// Windows 11 has a taskbar that touches the screen edge.
panel.floating = false;

// Windows 11 centres the Start button and the pinned apps.
if (style === "11") {
    panel.addWidget("org.kde.plasma.panelspacer");
}
var start = panel.addWidget("org.kde.plasma.kickoff");
start.currentConfigGroup = ["General"];
start.writeConfig("icon", "dumoos");
var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:dumoos-search.desktop",
    "applications:dumoos-taskview.desktop",
    "applications:org.kde.dolphin.desktop",
    "preferred://browser",
    "applications:org.kde.discover.desktop",
    "applications:dumoos-control-panel.desktop"
]);
// The second spacer (or the only one, for Windows 10) pushes the tray right.
panel.addWidget("org.kde.plasma.panelspacer");
panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget("org.kde.plasma.digitalclock");
panel.addWidget("org.kde.plasma.showdesktop");

desktops().forEach(function (desktop) {
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", "file:///usr/share/wallpapers/dumoos.svg");
});

/*global loadTemplate, desktopsForActivity, currentActivity, getApiVersion */

function activateWallpaperFn(desktopList) {
    for (let idx = 0; idx < desktopList.length; idx++) {
        const desktopObj = desktopList[idx];
        desktopObj.wallpaperPlugin = "Crimson-Nexus-Wallpaper";
    }
}

function mainFn() {
    loadTemplate("org.kubuntu.desktop.defaultPanel");
    const desktopList = desktopsForActivity(currentActivity());
    activateWallpaperFn(desktopList);
    return true;
}

const plasma_obj = getApiVersion(1);
mainFn();

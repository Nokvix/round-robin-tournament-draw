const { app, BrowserWindow, ipcMain, net, protocol } = require("electron");
const path = require("node:path");
const { pathToFileURL } = require("node:url");

const scheme = "round-robin";
const host = "app";
const appUrl = `${scheme}://${host}/`;
const dist = path.join(__dirname, "..", "dist-desktop");

protocol.registerSchemesAsPrivileged([
  { scheme, privileges: { standard: true, secure: true, supportFetchAPI: true } }
]);

function isAppUrl(url) {
  return url.protocol === `${scheme}:` && url.host === host;
}

app.on("web-contents-created", (_event, contents) => {
  contents.on("will-navigate", (event, url) => {
    if (!isAppUrl(new URL(url))) event.preventDefault();
  });

  contents.setWindowOpenHandler(({ url }) => {
    const target = new URL(url);
    const isRoundsPreview = target.pathname === "/" && target.searchParams.get("print") === "rounds";
    return { action: isAppUrl(target) && isRoundsPreview ? "allow" : "deny" };
  });
});

app.whenReady().then(() => {
  protocol.handle(scheme, (request) => {
    const url = new URL(request.url);
    const isAsset = /^\/assets\/[\w.-]+\.(js|css|woff2?)$/.test(url.pathname);

    if (!isAppUrl(url) || (url.pathname !== "/" && url.pathname !== "/app-icon.png" && !isAsset)) {
      return new Response("Not found", { status: 404 });
    }

    const relativePath = url.pathname === "/" ? "index.html" : url.pathname.slice(1);
    return net.fetch(pathToFileURL(path.join(dist, relativePath)).href);
  });

  ipcMain.handle("print-tournament", (event, mode) => {
    const sender = event.senderFrame;
    if (!sender || !isAppUrl(new URL(sender.url)) || (mode !== "table" && mode !== "rounds")) {
      throw new Error("Invalid print request");
    }

    return new Promise((resolve, reject) => {
      event.sender.print(
        { pageSize: "A4", landscape: mode === "table", printBackground: true },
        (success, reason) => {
          if (success || reason === "Print job canceled") resolve();
          else reject(new Error(reason));
        }
      );
    });
  });

  const window = new BrowserWindow({
    width: 1280,
    height: 900,
    fullscreen: true,
    icon: path.join(dist, "app-icon.png"),
    autoHideMenuBar: true,
    webPreferences: {
      preload: path.join(__dirname, "preload.cjs"),
      sandbox: true,
      contextIsolation: true,
      nodeIntegration: false
    }
  });

  window.webContents.on("before-input-event", (event, input) => {
    if (input.type === "keyDown" && input.key === "F11" && !input.isAutoRepeat) {
      event.preventDefault();
      window.setFullScreen(!window.isFullScreen());
    }
  });

  return window.loadURL(appUrl);
}).catch((error) => {
  console.error(error);
  app.exit(1);
});

app.on("window-all-closed", () => app.quit());

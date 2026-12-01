const { contextBridge, ipcRenderer } = require("electron");

contextBridge.exposeInMainWorld("desktop", {
  print: (mode) => ipcRenderer.invoke("print-tournament", mode)
});

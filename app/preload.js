const {contextBridge, ipcRenderer} = require("electron");
contextBridge.exposeInMainWorld("ngApp", {
  check: () => ipcRenderer.invoke("ng-check"),
  reload: () => ipcRenderer.invoke("ng-reload"),
  open: url => ipcRenderer.invoke("ng-open", url),
  onUpdate: cb => ipcRenderer.on("ng-update", (e, r) => cb(r))
});

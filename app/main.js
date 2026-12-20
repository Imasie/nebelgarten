// Flucht aus dem Nebelgarten – Windows-App mit Update-System über GitHub
const {app, BrowserWindow, ipcMain, shell, protocol, net, Menu} = require("electron");
const fs = require("fs"), path = require("path"), {pathToFileURL} = require("url");
const CFG = JSON.parse(fs.readFileSync(path.join(__dirname, "update.json"), "utf8")); // {repo, version, shell}
const API = process.env.NG_UPDATE_API || "https://api.github.com";
const BUILTIN = path.join(__dirname, "game");
const USERGAME = () => path.join(app.getPath("userData"), "game");
const readNum = f => { try{ return parseInt(fs.readFileSync(f, "utf8"), 10) || 0; }catch(e){ return 0; } };
const userVersion = () => fs.existsSync(path.join(USERGAME(), "index.html")) ? readNum(path.join(USERGAME(), "version.txt")) : 0;
const gameDir = () => userVersion() > CFG.version ? USERGAME() : BUILTIN;
const curVersion = () => Math.max(CFG.version, userVersion());
let win = null;

protocol.registerSchemesAsPrivileged([{scheme:"app", privileges:{standard:true, secure:true, supportFetchAPI:true}}]);

async function checkUpdate(){
  if(!CFG.repo) return {status:"error"};
  try{
    const res = await net.fetch(`${API}/repos/${CFG.repo}/releases/latest`, {headers:{"User-Agent":"Nebelgarten-Updater", "Accept":"application/vnd.github+json"}});
    if(!res.ok) return {status:"error"};
    const rel = await res.json();
    const v = parseInt(String(rel.tag_name || "").replace(/\D/g, ""), 10) || 0;
    if(v <= curVersion()) return {status:"none", version:curVersion()};
    const needShell = parseInt((String(rel.body || "").match(/app-version:\s*(\d+)/i) || [])[1] || "0", 10);
    if(needShell > (CFG.shell || 1)) return {status:"setup", version:v, url:rel.html_url};
    const asset = (rel.assets || []).find(a => a.name === "index.html");
    if(!asset) return {status:"error"};
    const g = await net.fetch(asset.browser_download_url, {headers:{"User-Agent":"Nebelgarten-Updater"}});
    if(!g.ok) return {status:"error"};
    const html = await g.text();
    if(!html.includes("GAME_VERSION")) return {status:"error"};
    const dir = USERGAME(); fs.mkdirSync(dir, {recursive:true});
    fs.copyFileSync(path.join(BUILTIN, "three.min.js"), path.join(dir, "three.min.js"));
    fs.writeFileSync(path.join(dir, "index.html.neu"), html);
    fs.renameSync(path.join(dir, "index.html.neu"), path.join(dir, "index.html"));
    fs.writeFileSync(path.join(dir, "version.txt"), String(v));
    return {status:"updated", version:v};
  }catch(e){ return {status:"error"}; }
}

function createWindow(){
  Menu.setApplicationMenu(null);
  win = new BrowserWindow({width:1280, height:800, backgroundColor:"#0d1020", title:"Flucht aus dem Nebelgarten",
    icon:path.join(__dirname, "icon.png"), autoHideMenuBar:true,
    webPreferences:{preload:path.join(__dirname, "preload.js"), contextIsolation:true, sandbox:true}});
  win.loadURL("app://spiel/index.html");
  win.webContents.setWindowOpenHandler(({url}) => { if(/^https:\/\//.test(url)) shell.openExternal(url); return {action:"deny"}; });
  win.webContents.on("before-input-event", (e, i) => { if(i.type === "keyDown" && i.key === "F11"){ win.setFullScreen(!win.isFullScreen()); e.preventDefault(); } });
  // beim Start still nach Updates suchen
  win.webContents.once("did-finish-load", () => setTimeout(async () => {
    const r = await checkUpdate(); if((r.status === "updated" || r.status === "setup") && win && !win.isDestroyed()) win.webContents.send("ng-update", r);
  }, 2500));
}

app.whenReady().then(() => {
  protocol.handle("app", req => {
    const u = new URL(req.url); const rel = decodeURIComponent(u.pathname).replace(/^\/+/, "") || "index.html";
    const base = gameDir(), file = path.normalize(path.join(base, rel));
    if(!file.startsWith(base)) return new Response("nein", {status:403});
    return net.fetch(pathToFileURL(file).toString());
  });
  ipcMain.handle("ng-check", () => checkUpdate());
  ipcMain.handle("ng-reload", () => { if(win) win.loadURL("app://spiel/index.html"); });
  ipcMain.handle("ng-open", (e, url) => { if(/^https:\/\/github\.com\//.test(String(url))) shell.openExternal(url); });
  createWindow();
});
app.on("window-all-closed", () => app.quit());

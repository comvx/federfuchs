"use strict";

// A toolbar click grants one connection for this browser profile. Disconnecting
// the native port also revokes the grant. Nothing is persisted across restarts.
let port;
let run;

chrome.action.onClicked.addListener(() => {
  if (port) {
    const old = port;
    disconnect(old);
    old.disconnect();
    return;
  }
  const current = chrome.runtime.connectNative("com.federfuchs.youtube");
  port = current;
  badge("…", "Verbindung wird hergestellt");
  current.onDisconnect.addListener(() => {
    void chrome.runtime.lastError;
    disconnect(current);
  });
  current.onMessage.addListener(message => {
    if (current !== port) return;
    receive(message, current).catch(() => {
      disconnect(current);
      current.disconnect();
    });
  });
});

function badge(text, title) {
  chrome.action.setBadgeText({text});
  chrome.action.setTitle({title});
}

function disconnect(current) {
  if (port !== current) return;
  run = undefined;
  port = undefined;
  badge("", "Federfuchs verbinden");
}

// Invalidate candidates even when one YouTube page changes to another. Neither
// URLs nor titles are retained to compare later. A new scan starts a fresh set.
function invalidate(tabId) {
  if (!run) return;
  run.candidates.delete(tabId);
  if (run.target?.id === tabId) run.target = undefined;
}
chrome.tabs.onUpdated.addListener((id, change) => {
  if ("url" in change || change.status === "loading") invalidate(id);
});
chrome.tabs.onRemoved.addListener(invalidate);
chrome.tabs.onDetached.addListener(invalidate);
chrome.tabs.onMoved.addListener(invalidate);
chrome.tabs.onReplaced.addListener((_, removed) => invalidate(removed));

function eligible(tab) {
  if (!tab || tab.incognito || tab.pendingUrl || tab.status === "loading" || !tab.url) return false;
  try {
    const url = new URL(tab.url);
    return (url.protocol === "http:" || url.protocol === "https:") &&
      !url.username && !url.password &&
      ["youtube.com", "www.youtube.com", "m.youtube.com", "youtu.be", "www.youtu.be"].includes(url.hostname);
  } catch { return false; }
}

// Keep URL-bearing browser objects out of the animation state, even while
// waiting for another extension API call to finish.
async function position(id) {
  const tab = await chrome.tabs.get(id);
  return eligible(tab) ? {index:tab.index, windowId:tab.windowId} : undefined;
}

async function receive(message, current) {
  if (message?.type === "ready") {
    badge("AN", "Federfuchs trennen");
    return;
  }
  if (!/^[0-9a-f]{32}$/.test(message?.run)) return;
  if (message.type === "scan") {
    const session = run = { key: message.run, candidates: new Map(), serial: 0 };
    // Only opaque browser-local IDs and window IDs survive this await.
    const candidates = await chrome.tabs.query({windowType: "normal"})
      .then(tabs => tabs.filter(eligible).map(t => [t.id, t.windowId]));
    if (run !== session) return;
    session.candidates = new Map(candidates.reverse());
    return offer(session, current, false);
  }
  const session = run;
  if (!session || message.run !== session.key) return;
  if (message.type === "cancel") {
    run = undefined;
    return;
  }
  if (message.type !== "hit" || session.serial !== message.serial || !session.waiting) return;
  session.waiting = false;
  const target = session.target;
  let closed = false;
  if (target) {
    try {
      const tab = await position(target.id);
      // Last possible check before the single irreversible browser action.
      if (run === session && session.target === target && tab &&
          tab.windowId === target.windowId && tab.index === target.index) {
        await chrome.tabs.remove(target.id);
        closed = true;
      }
    } catch { /* Tab or window disappeared. */ }
  }
  if (run === session) return offer(session, current, closed);
}

async function offer(session, current, closed) {
  for (const [id, windowId] of session.candidates) {
    session.candidates.delete(id);
    const target = session.target = {id, windowId};
    let win, tab, count;
    try {
      win = await chrome.windows.get(windowId);
      count = await chrome.tabs.query({windowId}).then(tabs => tabs.length);
      tab = await position(id);
    } catch { continue; }
    if (run !== session) return;
    if (session.target !== target || win.type !== "normal" || win.incognito ||
        !tab || tab.windowId !== windowId || tab.index >= count) continue;
    target.index = tab.index;
    session.waiting = true;
    current.postMessage({
      type: "target", run: session.key, serial: ++session.serial, closed,
      index: tab.index, count, left: win.left, top: win.top,
      width: win.width, height: win.height,
      focused: win.focused && win.state !== "minimized"
    });
    return;
  }
  if (run === session) {
    run = undefined;
    current.postMessage({type:"done", run:session.key, closed});
  }
}

// Toolbar click → send the tab URL to the native host, show progress on the badge.
// The host does the real work and posts a desktop notification itself.
const HOST = 'local.get_transcript';
const YOUTUBE = /^https:\/\/(www\.|m\.)?(youtube\.com|youtu\.be)\//;

function badge(tabId, text, color) {
  chrome.action.setBadgeText({ tabId, text });
  if (color) chrome.action.setBadgeBackgroundColor({ tabId, color });
}

chrome.action.onClicked.addListener(async (tab) => {
  // activeTab grants tab.url only for this click; no broad "tabs" permission needed.
  if (!tab.url || !YOUTUBE.test(tab.url)) {
    badge(tab.id, '✗', '#b00020');
    chrome.action.setTitle({ tabId: tab.id, title: 'Not a YouTube page' });
    return;
  }
  badge(tab.id, '…', '#666');
  try {
    const reply = await chrome.runtime.sendNativeMessage(HOST, { url: tab.url });
    badge(tab.id, reply.ok ? '✓' : '✗', reply.ok ? '#1b7f3b' : '#b00020');
    chrome.action.setTitle({ tabId: tab.id, title: reply.ok ? `Saved: ${reply.file}` : reply.error });
  } catch (e) {
    // Host missing/misregistered lands here (e.g. "Specified native messaging host not found").
    badge(tab.id, '!', '#b00020');
    chrome.action.setTitle({ tabId: tab.id, title: String(e.message || e) });
  }
});

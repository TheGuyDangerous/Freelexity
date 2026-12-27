(() => {
  const scripts = [...document.scripts].map((script) => script.textContent).join('\n');
  const picture = /\["(https?:[^"\s]+?)",\s*\d+,\s*\d+\]/g;

  const picturesOf = (id) => {
    const start = scripts.indexOf(`"${id}",["http`);
    if (start < 0) return null;
    let thumbnail = null;
    for (const match of scripts.slice(start, start + 4000).matchAll(picture)) {
      const url = JSON.parse(`"${match[1]}"`);
      if (!/(^|\.)gstatic\.com$/.test(new URL(url).hostname)) return { url, thumbnail };
      thumbnail = thumbnail || url;
    }
    return null;
  };

  const results = [];
  for (const tile of document.querySelectorAll('[data-lpage]')) {
    const found = picturesOf(tile.getAttribute('data-docid'));
    if (found) results.push({ ...found, page: tile.getAttribute('data-lpage') });
  }

  const root = document.querySelector('#rso');
  const isNew = !window.freelexitySeen;
  window.freelexitySeen = true;
  const hasSearchPage = !!document.querySelector('#rso, #search, #topstuff, #botstuff');
  const list = root || document.querySelector(hasSearchPage ? '#search' : 'body');
  return JSON.stringify({
    address: window.freelexityLeft ? 'about:blank' : location.href,
    state: document.readyState,
    isNew,
    links: list ? list.querySelectorAll('a[href]').length : 0,
    hasSearchPage,
    results: results.slice(0, 20),
  });
})()

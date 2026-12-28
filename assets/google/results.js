(() => {
  const headings = 'h3, [role="heading"][aria-level="3"]';
  const ads = '#tads, #tadsb, #bottomads, [data-text-ad]';
  const clean = (text) => (text || '').replace(/\s+/g, ' ').trim();
  const isGoogle = (host) => /(^|\.)google\.[a-z.]+$/.test(host);

  const target = (link) => {
    try {
      const url = new URL(link.getAttribute('href'), document.baseURI);
      if (!/^https?:$/.test(url.protocol)) return null;
      if (!isGoogle(url.hostname)) return { url: url.href.split('#')[0], hidden: false };
      if (url.pathname === '/goto') return { url: url.href, hidden: true };
      if (url.pathname !== '/url') {
        return url.hostname === 'www.google.com' ? null : { url: url.href, hidden: false };
      }
      const real = url.searchParams.get('q') || url.searchParams.get('url');
      return /^https?:/.test(real || '') ? { url: real, hidden: false } : null;
    } catch (error) {
      return null;
    }
  };

  const root = document.querySelector('#rso');
  const rows = [...(root ? root.querySelectorAll('a[href]') : [])]
    .map((link) => ({ link, heading: link.querySelector(headings), target: target(link) }))
    .filter((row) => row.heading && row.target && !row.link.closest(ads));

  const boxOf = (link) => {
    let box = link;
    while (
      box.parentElement !== root &&
      !rows.some((row) => row.link !== link && box.parentElement.contains(row.link))
    ) {
      box = box.parentElement;
    }
    return box;
  };

  const longestText = (box, link) => {
    let longest = '';
    for (const element of box.querySelectorAll('*')) {
      if (link.contains(element) || element.contains(link)) continue;
      if (element.closest('script, style, template, g-img')) continue;
      const hasOwnText = [...element.childNodes].some(
        (node) => node.nodeType === 3 && node.textContent.trim().length > 20,
      );
      const text = hasOwnText ? clean(element.textContent) : '';
      if (text.length > longest.length) longest = text;
    }
    return longest;
  };

  const siteTexts = (link, heading) => {
    const walker = document.createTreeWalker(link, NodeFilter.SHOW_TEXT);
    const texts = [];
    while (walker.nextNode()) {
      const text = clean(walker.currentNode.textContent);
      if (text && !heading.contains(walker.currentNode)) texts.push(text);
    }
    return texts;
  };

  const addressOf = (image) => {
    const source = image.getAttribute('src') || '';
    if (/^(https:|data:image\/(png|jpeg|webp))/.test(source)) return source;
    return ((window.google && window.google.ldi) || {})[image.id] || null;
  };

  const pictureIn = (images, isRight) => {
    const right = images.filter((image) => isRight(image.clientWidth));
    return right.map(addressOf).find((address) => address && !/\.svg$/.test(address)) || null;
  };

  const isVideo = (box) =>
    [...box.querySelectorAll('[aria-label]')].some((element) =>
      /\d:\d\d\s*$/.test(element.getAttribute('aria-label')),
    );

  const seen = new Set();
  const results = [];
  for (const { link, heading, target } of rows) {
    if (seen.has(target.url)) continue;
    seen.add(target.url);
    const box = boxOf(link);
    const known = box.querySelector('.VwiC3b');
    const snippet = clean(known && known.textContent) || longestText(box, link);
    results.push({
      title: clean(heading.textContent),
      url: target.url,
      hidden: target.hidden,
      site: siteTexts(link, heading).slice(0, 4),
      snippet: snippet.slice(0, 400),
      icon: pictureIn([...link.querySelectorAll('img')], (width) => width < 48),
      picture: pictureIn([...box.querySelectorAll('img')], (width) => width > 60),
      isVideo: isVideo(box),
    });
  }

  const asked = [...document.querySelectorAll('.related-question-pair[data-q]')];
  const questions = [...new Set(asked.map((box) => clean(box.getAttribute('data-q'))))];

  const after = document.querySelector('#botstuff');
  const isListComplete =
    !!root && !!after && root.compareDocumentPosition(after) === Node.DOCUMENT_POSITION_FOLLOWING;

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
    isListComplete,
    results,
    questions: questions.slice(0, 4),
  });
})()

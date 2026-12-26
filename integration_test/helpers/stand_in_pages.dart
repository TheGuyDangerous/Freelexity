const checkHtml = '''
<!DOCTYPE html>
<title>Stand-in check</title>
<style>
  body { font: 14px arial, sans-serif; margin: 20px; max-width: 400px }
  hr { border: 0; border-top: 1px solid #ccc; margin: 16px 0 }
  #box { border: 1px solid #d3d3d3; background: #f9f9f9; border-radius: 3px;
    width: 276px; padding: 22px 12px; display: flex; gap: 12px }
  #tick { width: 24px; height: 24px; border: 2px solid #c1c1c1; background: #fff }
  #grid { display: none; position: absolute; top: 20px; left: 12px; width: 320px;
    background: #fff; border: 1px solid #ccc; box-shadow: 0 0 8px #0003 }
  #grid p { background: #1a73e8; color: #fff; margin: 7px; padding: 20px; font-size: 20px }
  #tiles { display: grid; grid-template-columns: repeat(3, 1fr); gap: 4px; padding: 7px }
  #tiles i { aspect-ratio: 1; background: linear-gradient(#9bc, #675) }
  #grid button { float: right; margin: 7px; padding: 12px 24px; border: 0;
    background: #1a73e8; color: #fff }
</style>
<hr>
<div id="box" onclick="openGrid()"><div id="tick"></div>I'm not a robot</div>
<hr>
<b>About this page</b>
<p>Our systems have detected unusual traffic from your computer network.</p>
<div id="grid"><p>Select all squares with bicycles</p>
  <div id="tiles"><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i></div>
  <button onclick="solve()">VERIFY</button></div>
<script>
  function openGrid() { document.querySelector('#grid').style.display = 'block'; }
  function solve() {
    history.pushState(null, '', '/search?q=jaguar');
    document.body.innerHTML = `RESULTS`;
  }
</script>
''';

const resultsHtml = '''
<div id="rso">
  <div><a href="/goto?url=one"><div role="heading" aria-level="3">Jaguar</div>
    <span>Wikipedia</span><cite>https://en.wikipedia.org › wiki</cite></a>
    <div class="VwiC3b">The jaguar is the largest cat of the Americas and
      reaches about 80 km/h over short distances.</div></div>
  <div><a href="/goto?url=two"><div role="heading" aria-level="3">Jaguar facts</div>
    <span>YouTube · Big Cats</span></a>
    <div class="VwiC3b">Everything about the third largest cat in the world.</div></div>
  <div><a href="https://example.com/jaguar"><h3>How fast is a jaguar?</h3></a>
    <div class="VwiC3b">Jaguars are strong swimmers and climb well.</div></div>
</div>
''';

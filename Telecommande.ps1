# Telecommande PowerPoint pour telephone
# Lance un petit serveur sur l'ordinateur. Le telephone ouvre une page web
# et chaque bouton envoie une touche clavier a PowerPoint (fleches, ecran noir).

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms

# Code secret pour que personne d'autre sur le Wi-Fi ne puisse piloter la presentation
$code = Get-Random -Minimum 1000 -Maximum 10000

$keys = @{
    'next'  = '{RIGHT}'
    'prev'  = '{LEFT}'
    'black' = 'b'
}

$html = @'
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
<meta name="apple-mobile-web-app-capable" content="yes">
<title>T&eacute;l&eacute;commande</title>
<style>
  * { box-sizing: border-box; margin: 0; -webkit-tap-highlight-color: transparent; }
  html, body { height: 100%; }
  body { background: #111; color: #eee; font-family: system-ui, sans-serif;
         display: flex; flex-direction: column; gap: 12px; padding: 12px;
         user-select: none; -webkit-user-select: none; touch-action: manipulation; }
  #top { display: flex; justify-content: space-between; align-items: center; }
  #timer { font-size: 2.4rem; font-variant-numeric: tabular-nums; padding: 4px 12px;
           border-radius: 10px; background: #222; border: none; color: #eee; }
  #status { font-size: .9rem; color: #888; text-align: right; }
  button { border: none; border-radius: 18px; color: #fff; font-weight: 700;
           font-family: inherit; cursor: pointer; transition: transform .05s, filter .1s; }
  button:active { transform: scale(.97); filter: brightness(1.3); }
  #next { flex: 3; background: #1f7a3d; font-size: 3rem; }
  #row { flex: 1; display: flex; gap: 12px; }
  #prev { flex: 2; background: #34495e; font-size: 1.6rem; }
  #black { flex: 1; background: #000; border: 2px solid #444; font-size: 1.1rem; }
  .err { background: #a12 !important; }
</style>
</head>
<body>
  <div id="top">
    <button id="timer" title="Toucher : d&eacute;marrer / pause. Appui long : remise &agrave; z&eacute;ro">00:00</button>
    <div id="status">Connect&eacute;</div>
  </div>
  <button id="next">SUIVANT &#9654;</button>
  <div id="row">
    <button id="prev">&#9664; Pr&eacute;c&eacute;dent</button>
    <button id="black">&Eacute;cran<br>noir</button>
  </div>
<script>
  const base = location.pathname.replace(/\/$/, '');
  const status = document.getElementById('status');
  async function send(cmd, btn) {
    if (navigator.vibrate) navigator.vibrate(30);
    try {
      const r = await fetch(base + '/k/' + cmd, { method: 'POST', cache: 'no-store' });
      if (!r.ok) throw new Error(r.status);
      status.textContent = 'Connect&eacute;';
      status.style.color = '#888';
    } catch (e) {
      btn.classList.add('err');
      setTimeout(() => btn.classList.remove('err'), 600);
      status.textContent = 'Pas de connexion !';
      status.style.color = '#f55';
    }
  }
  for (const id of ['next', 'prev', 'black']) {
    const b = document.getElementById(id);
    b.addEventListener('click', () => send(id, b));
  }

  // Chronom&egrave;tre : toucher = d&eacute;marrer/pause, appui long = remise &agrave; z&eacute;ro
  const t = document.getElementById('timer');
  let start = null, acc = 0, tick = null, pressTimer = null, longPress = false;
  const fmt = ms => { const s = Math.floor(ms / 1000);
    return String(Math.floor(s / 60)).padStart(2, '0') + ':' + String(s % 60).padStart(2, '0'); };
  const draw = () => { t.textContent = fmt(acc + (start ? Date.now() - start : 0)); };
  t.addEventListener('pointerdown', () => { longPress = false;
    pressTimer = setTimeout(() => { longPress = true; start = null; acc = 0;
      clearInterval(tick); tick = null; draw(); }, 800); });
  t.addEventListener('pointerup', () => clearTimeout(pressTimer));
  t.addEventListener('click', () => {
    if (longPress) return;
    if (start) { acc += Date.now() - start; start = null; clearInterval(tick); tick = null; }
    else { start = Date.now(); tick = setInterval(draw, 250); }
    draw();
  });
</script>
</body>
</html>
'@

function Send-Response($stream, [string]$status, [string]$ctype, [string]$body) {
    $b = [Text.Encoding]::UTF8.GetBytes($body)
    $head = "HTTP/1.1 $status`r`nContent-Type: $ctype`r`nContent-Length: $($b.Length)`r`nCache-Control: no-store`r`nConnection: close`r`n`r`n"
    $hb = [Text.Encoding]::ASCII.GetBytes($head)
    $stream.Write($hb, 0, $hb.Length)
    $stream.Write($b, 0, $b.Length)
    $stream.Flush()
}

function Handle-Client($client) {
    $stream = $client.GetStream()
    $buf = New-Object byte[] 8192
    $n = $stream.Read($buf, 0, $buf.Length)
    $req = [Text.Encoding]::ASCII.GetString($buf, 0, $n)
    $first = ($req -split "`r`n")[0]
    $parts = $first -split ' '
    if ($parts.Count -lt 2) { return }
    $path = ($parts[1] -split '\?')[0].TrimEnd('/')

    if ($path -eq "/$code") {
        Send-Response $stream '200 OK' 'text/html; charset=utf-8' $html
    }
    elseif ($path -match "^/$code/k/(\w+)$" -and $keys.ContainsKey($Matches[1])) {
        $cmd = $Matches[1]
        [System.Windows.Forms.SendKeys]::SendWait($keys[$cmd])
        $label = @{ next = 'Suivant'; prev = 'Precedent'; black = 'Ecran noir' }[$cmd]
        Write-Host ("  {0:HH:mm:ss}  {1}" -f (Get-Date), $label) -ForegroundColor DarkGray
        Send-Response $stream '200 OK' 'text/plain' 'ok'
    }
    else {
        Send-Response $stream '404 Not Found' 'text/plain; charset=utf-8' 'Adresse incorrecte : verifie le code affiche sur l''ordinateur.'
    }
}

# Demarre le serveur sur le premier port libre
$listener = $null
foreach ($p in 8080..8099) {
    try {
        $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Any, $p)
        $listener.Start()
        $port = $p
        break
    } catch { $listener = $null }
}
if (-not $listener) { Write-Host 'Impossible de demarrer : aucun port libre entre 8080 et 8099.' -ForegroundColor Red; exit 1 }

# Adresses de l'ordinateur sur le reseau
$ips = [System.Net.Dns]::GetHostAddresses([System.Net.Dns]::GetHostName()) |
    Where-Object { $_.AddressFamily -eq 'InterNetwork' -and -not $_.ToString().StartsWith('127.') -and -not $_.ToString().StartsWith('169.254.') } |
    ForEach-Object { $_.ToString() }

Clear-Host
Write-Host ''
Write-Host '  ================ TELECOMMANDE PRETE ================' -ForegroundColor Green
Write-Host ''
Write-Host '  Sur ton telephone (meme Wi-Fi), ouvre dans le navigateur :' -ForegroundColor White
Write-Host ''
if ($ips) {
    foreach ($ip in $ips) { Write-Host "      http://${ip}:$port/$code" -ForegroundColor Yellow }
    if (@($ips).Count -gt 1) { Write-Host '  (plusieurs adresses : essaie la premiere, sinon la suivante)' -ForegroundColor DarkGray }
} else {
    Write-Host '  Aucun reseau detecte ! Connecte l''ordinateur au Wi-Fi puis relance.' -ForegroundColor Red
}
Write-Host ''
Write-Host '  Ensuite : lance ton diaporama PowerPoint (F5) et clique' -ForegroundColor White
Write-Host '  une fois dessus pour qu''il soit au premier plan.' -ForegroundColor White
Write-Host ''
Write-Host '  Laisse cette fenetre ouverte (tu peux la reduire).' -ForegroundColor DarkGray
Write-Host '  Pour arreter : ferme cette fenetre.' -ForegroundColor DarkGray
Write-Host '  ====================================================' -ForegroundColor Green
Write-Host ''

# Boucle principale (non bloquante, pour que les connexions inactives du navigateur ne genent pas)
$clients = New-Object System.Collections.ArrayList
try {
    while ($true) {
        while ($listener.Pending()) {
            [void]$clients.Add(@{ c = $listener.AcceptTcpClient(); t = Get-Date })
        }
        foreach ($e in @($clients)) {
            $c = $e.c
            try {
                if ($c.Available -gt 0) {
                    Handle-Client $c
                    $c.Close(); $clients.Remove($e)
                } elseif (((Get-Date) - $e.t).TotalSeconds -gt 10) {
                    $c.Close(); $clients.Remove($e)
                }
            } catch {
                try { $c.Close() } catch {}
                $clients.Remove($e)
            }
        }
        Start-Sleep -Milliseconds 15
    }
} finally {
    $listener.Stop()
}

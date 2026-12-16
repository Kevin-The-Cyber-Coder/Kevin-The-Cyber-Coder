#requires -Version 5.1
<#
    Generates the glassmorphism SVG assets used by the GitHub profile README.
    Run from the repository root:
        powershell -ExecutionPolicy Bypass -File scripts/generate-assets.ps1
#>

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$assets = Join-Path $root 'assets'
$kevin = Join-Path $root 'kevin.png'
New-Item -ItemType Directory -Force -Path $assets | Out-Null

$dark = @{
    BG1 = '#050B1A'; BG2 = '#0B1226'; BG3 = '#111C3A'
    GLASS1 = '0.10'; GLASS2 = '0.03'
    STROKE = '#94A3B8'; TEXT = '#F8FAFC'; MUTED = '#94A3B8'
    SKY = '#38BDF8'; BLUE = '#2563EB'; VIOLET = '#8B5CF6'; WHITE = '#FFFFFF'
    GRID = 'rgba(148,163,184,0.08)'
}
$light = @{
    BG1 = '#EAF6FF'; BG2 = '#F8FAFC'; BG3 = '#DBEAFE'
    GLASS1 = '0.82'; GLASS2 = '0.42'
    STROKE = '#2563EB'; TEXT = '#0B1226'; MUTED = '#475569'
    SKY = '#0EA5E9'; BLUE = '#2563EB'; VIOLET = '#7C3AED'; WHITE = '#FFFFFF'
    GRID = 'rgba(37,99,235,0.06)'
}

function Render([string]$template, [hashtable]$map) {
    $out = $template
    foreach ($key in $map.Keys) {
        $out = $out.Replace('{{' + $key + '}}', [string]$map[$key])
    }
    return $out
}

function Write-Svg([string]$name, [string]$svg) {
    $path = Join-Path $assets $name
    [System.IO.File]::WriteAllText($path, $svg, [System.Text.UTF8Encoding]::new($false))
    Write-Host "  wrote assets/$name"
}

# ---------------------------------------------------------------------------
# Hero: Kevin OS glass dashboard
# ---------------------------------------------------------------------------
$heroTemplate = @'
<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="560" viewBox="0 0 1200 560" role="img" aria-label="Kevin OS glass dashboard for Mukeshimana Kevin, Kevin The Cyber Coder">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="{{BG1}}"/><stop offset="0.55" stop-color="{{BG2}}"/><stop offset="1" stop-color="{{BG3}}"/>
    </linearGradient>
    <linearGradient id="glass" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity="{{GLASS1}}"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="{{GLASS2}}"/>
    </linearGradient>
    <linearGradient id="stroke" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="{{SKY}}" stop-opacity="0.65"/><stop offset="0.5" stop-color="{{BLUE}}" stop-opacity="0.35"/><stop offset="1" stop-color="{{VIOLET}}" stop-opacity="0.55"/>
    </linearGradient>
    <linearGradient id="accent" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="{{SKY}}"/><stop offset="0.5" stop-color="{{BLUE}}"/><stop offset="1" stop-color="{{VIOLET}}"/>
    </linearGradient>
    <linearGradient id="shine" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#FFFFFF" stop-opacity="0"/><stop offset="0.5" stop-color="#FFFFFF" stop-opacity="0.18"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/>
    </linearGradient>
    <pattern id="grid" width="40" height="40" patternUnits="userSpaceOnUse">
      <path d="M40 0H0V40" fill="none" stroke="{{GRID}}" stroke-width="1"/>
    </pattern>
    <filter id="blur60" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="60"/></filter>
    <filter id="glow" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="6" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <clipPath id="frame"><rect x="0" y="0" width="1200" height="560" rx="28"/></clipPath>
    <clipPath id="mainClip"><rect x="40" y="110" width="640" height="400" rx="26"/></clipPath>
  </defs>
  <g clip-path="url(#frame)">
    <rect width="1200" height="560" fill="url(#bg)"/>
    <rect width="1200" height="560" fill="url(#grid)" opacity="0.6"/>
    <circle cx="1040" cy="80" r="240" fill="{{VIOLET}}" opacity="0.22" filter="url(#blur60)"><animate attributeName="opacity" values="0.16;0.26;0.16" dur="9s" repeatCount="indefinite"/></circle>
    <circle cx="160" cy="500" r="260" fill="{{SKY}}" opacity="0.14" filter="url(#blur60)"><animate attributeName="opacity" values="0.10;0.20;0.10" dur="11s" repeatCount="indefinite"/></circle>
    <circle cx="760" cy="300" r="190" fill="{{BLUE}}" opacity="0.18" filter="url(#blur60)"/>

    <!-- top bar -->
    <rect x="40" y="28" width="1120" height="56" rx="18" fill="url(#glass)" stroke="url(#stroke)"/>
    <circle cx="68" cy="56" r="6" fill="#F87171"/><circle cx="88" cy="56" r="6" fill="#FBBF24"/><circle cx="108" cy="56" r="6" fill="#34D399"/>
    <text x="132" y="62" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="15" font-weight="700" letter-spacing="2.5" fill="{{TEXT}}">KEVIN OS</text>
    <text x="236" y="62" font-family="'JetBrains Mono',Consolas,monospace" font-size="11" fill="{{MUTED}}">v2.0 &#183; cyber edition</text>
    <rect x="900" y="40" width="132" height="32" rx="16" fill="{{SKY}}" fill-opacity="0.10" stroke="{{SKY}}" stroke-opacity="0.35"/>
    <circle cx="920" cy="56" r="5" fill="#22C55E"><animate attributeName="r" values="4;6;4" dur="2.4s" repeatCount="indefinite"/></circle>
    <text x="934" y="61" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="11" font-weight="700" letter-spacing="1.5" fill="{{SKY}}">ONLINE</text>
    <text x="1128" y="61" text-anchor="end" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="11" letter-spacing="1.5" fill="{{MUTED}}">KIGALI &#183; RWANDA</text>

    <!-- profile panel -->
    <rect x="40" y="110" width="640" height="400" rx="26" fill="url(#glass)" stroke="url(#stroke)"/>
    <g clip-path="url(#mainClip)">
      <g transform="rotate(18 40 110)">
        <rect x="-300" y="0" width="260" height="560" fill="url(#shine)">
          <animateTransform attributeName="transform" type="translate" values="0 0;1500 0" dur="7s" repeatCount="indefinite"/>
        </rect>
      </g>
    </g>
    <text x="76" y="154" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="11" font-weight="700" letter-spacing="3" fill="{{SKY}}">PROFILE</text>
    <text x="76" y="222" font-family="'Bodoni Moda','Didot','Playfair Display',Georgia,serif" font-size="54" font-weight="700" letter-spacing="1" fill="{{TEXT}}">MUKESHIMANA</text>
    <text x="76" y="282" font-family="'Bodoni Moda','Didot','Playfair Display',Georgia,serif" font-size="54" font-weight="700" letter-spacing="1" fill="{{TEXT}}">KEVIN</text>
    <text x="76" y="328" font-family="'Bodoni Moda','Didot','Playfair Display',Georgia,serif" font-size="28" font-style="italic" fill="{{SKY}}">Kevin The Cyber Coder</text>
    <text x="76" y="364" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="14" fill="{{MUTED}}">Full-Stack Software Developer &#183; AI Enthusiast</text>
    <text x="76" y="388" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="14" fill="{{MUTED}}">Technology Innovator &#183; Aspiring Entrepreneur</text>
    <line x1="76" y1="414" x2="644" y2="414" stroke="{{STROKE}}" stroke-opacity="0.45"/>
    <g font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="11" font-weight="700" letter-spacing="1.4">
      <rect x="76" y="436" width="112" height="32" rx="16" fill="{{SKY}}" fill-opacity="0.10" stroke="{{SKY}}" stroke-opacity="0.35"/><text x="132" y="457" text-anchor="middle" fill="{{SKY}}">FULL-STACK</text>
      <rect x="198" y="436" width="126" height="32" rx="16" fill="{{VIOLET}}" fill-opacity="0.10" stroke="{{VIOLET}}" stroke-opacity="0.35"/><text x="261" y="457" text-anchor="middle" fill="{{VIOLET}}">AI &amp; AGENTIC</text>
      <rect x="334" y="436" width="136" height="32" rx="16" fill="{{BLUE}}" fill-opacity="0.10" stroke="{{BLUE}}" stroke-opacity="0.35"/><text x="402" y="457" text-anchor="middle" fill="{{BLUE}}">CYBERSECURITY</text>
    </g>
    <g font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="12" fill="{{MUTED}}">
      <circle cx="82" cy="490" r="3" fill="{{SKY}}"/><text x="94" y="494">Kigali, Rwanda</text>
      <circle cx="216" cy="490" r="3" fill="{{VIOLET}}"/><text x="228" y="494">Open to collaboration</text>
    </g>

    <!-- focus card -->
    <g>
      <animateTransform attributeName="transform" type="translate" values="0 0;0 -5;0 0" dur="7s" repeatCount="indefinite"/>
      <rect x="710" y="110" width="450" height="190" rx="24" fill="url(#glass)" stroke="url(#stroke)"/>
      <text x="738" y="150" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="11" font-weight="700" letter-spacing="3" fill="{{SKY}}">CURRENT FOCUS</text>
      <g font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="13" fill="{{TEXT}}">
        <circle cx="746" cy="182" r="5" fill="{{SKY}}"/><text x="762" y="187">Full-Stack Engineering</text>
        <rect x="1036" y="174" width="94" height="24" rx="12" fill="{{SKY}}" fill-opacity="0.12" stroke="{{SKY}}" stroke-opacity="0.3"/><text x="1083" y="190" text-anchor="middle" font-size="9" font-weight="700" letter-spacing="1" fill="{{SKY}}">BUILDING</text>
        <circle cx="746" cy="220" r="5" fill="{{VIOLET}}"/><text x="762" y="225">AI &amp; Agentic Systems</text>
        <rect x="1036" y="212" width="94" height="24" rx="12" fill="{{VIOLET}}" fill-opacity="0.12" stroke="{{VIOLET}}" stroke-opacity="0.3"/><text x="1083" y="228" text-anchor="middle" font-size="9" font-weight="700" letter-spacing="1" fill="{{VIOLET}}">EXPLORING</text>
        <circle cx="746" cy="258" r="5" fill="{{BLUE}}"/><text x="762" y="263">Cybersecurity &amp; Secure Systems</text>
        <rect x="1036" y="250" width="94" height="24" rx="12" fill="{{BLUE}}" fill-opacity="0.12" stroke="{{BLUE}}" stroke-opacity="0.3"/><text x="1083" y="266" text-anchor="middle" font-size="9" font-weight="700" letter-spacing="1" fill="{{BLUE}}">LEARNING</text>
      </g>
    </g>

    <!-- featured card -->
    <g>
      <animateTransform attributeName="transform" type="translate" values="0 0;0 5;0 0" dur="8s" repeatCount="indefinite"/>
      <rect x="710" y="320" width="450" height="190" rx="24" fill="url(#glass)" stroke="url(#stroke)"/>
      <text x="738" y="360" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="11" font-weight="700" letter-spacing="3" fill="{{VIOLET}}">FEATURED BUILD</text>
      <text x="738" y="404" font-family="'Bodoni Moda','Didot','Playfair Display',Georgia,serif" font-size="30" font-weight="700" fill="{{TEXT}}">GuraNeza</text>
      <text x="738" y="430" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="13" fill="{{MUTED}}">MERN marketplace for Rwanda</text>
      <g transform="translate(1040 370)">
        <circle cx="40" cy="40" r="38" fill="{{SKY}}" fill-opacity="0.08" stroke="{{SKY}}" stroke-opacity="0.25"/>
        <path d="M16 28 h8 l7 32 h32 l8 -24 h-38" fill="none" stroke="{{SKY}}" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>
        <path d="M28 46 h22" stroke="{{VIOLET}}" stroke-width="2.5" stroke-linecap="round"/>
        <circle cx="34" cy="72" r="4" fill="{{SKY}}"/>
        <circle cx="58" cy="72" r="4" fill="{{SKY}}"/>
      </g>
      <g font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="12" font-weight="700" fill="{{SKY}}">
        <text x="738" y="478">VIEW ON GITHUB</text>
        <path d="M842 474 h18 m-6 -6 l6 6 l-6 6" fill="none" stroke="{{SKY}}" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
      </g>
    </g>

    <rect x="40" y="536" width="1120" height="2" rx="1" fill="url(#accent)" opacity="0.7"/>
  </g>
</svg>
'@

# ---------------------------------------------------------------------------
# Terminal section
# ---------------------------------------------------------------------------
$terminalTemplate = @'
<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="360" viewBox="0 0 1000 360" role="img" aria-label="Cyber terminal profile for Mukeshimana Kevin">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{{BG1}}"/><stop offset="1" stop-color="{{BG2}}"/></linearGradient>
    <linearGradient id="glass" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="{{GLASS1}}"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="{{GLASS2}}"/></linearGradient>
    <linearGradient id="stroke" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{{SKY}}" stop-opacity="0.55"/><stop offset="1" stop-color="{{VIOLET}}" stop-opacity="0.45"/></linearGradient>
    <pattern id="grid" width="40" height="40" patternUnits="userSpaceOnUse"><path d="M40 0H0V40" fill="none" stroke="{{GRID}}" stroke-width="1"/></pattern>
    <filter id="blur60" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="60"/></filter>
    <clipPath id="frame"><rect x="0" y="0" width="1000" height="360" rx="24"/></clipPath>
  </defs>
  <g clip-path="url(#frame)">
    <rect width="1000" height="360" fill="url(#bg)"/>
    <rect width="1000" height="360" fill="url(#grid)" opacity="0.5"/>
    <circle cx="860" cy="40" r="180" fill="{{VIOLET}}" opacity="0.18" filter="url(#blur60)"/>
    <circle cx="120" cy="320" r="200" fill="{{SKY}}" opacity="0.12" filter="url(#blur60)"/>
    <rect x="20" y="20" width="960" height="320" rx="24" fill="url(#glass)" stroke="url(#stroke)"/>
    <path d="M20 44 a24 24 0 0 1 24 -24 h912 a24 24 0 0 1 24 24 v24 h-960 z" fill="#FFFFFF" fill-opacity="{{GLASS1}}"/>
    <line x1="20" y1="68" x2="980" y2="68" stroke="{{STROKE}}" stroke-opacity="0.4"/>
    <circle cx="48" cy="44" r="5" fill="#F87171"/><circle cx="66" cy="44" r="5" fill="#FBBF24"/><circle cx="84" cy="44" r="5" fill="#34D399"/>
    <text x="108" y="49" font-family="'JetBrains Mono',Consolas,monospace" font-size="11" fill="{{MUTED}}">kevin@cyber &#8212; zsh</text>
    <text x="952" y="49" text-anchor="end" font-family="'JetBrains Mono',Consolas,monospace" font-size="10" fill="{{MUTED}}">80&#215;24</text>
    <g font-family="'JetBrains Mono','Fira Code',Consolas,monospace" font-size="14">
      <text x="56" y="108" fill="{{SKY}}">$ <tspan fill="{{TEXT}}">whoami</tspan></text>
      <text x="56" y="134" fill="{{MUTED}}">mukeshimana kevin &#183; full-stack developer</text>
      <text x="56" y="170" fill="{{SKY}}">$ <tspan fill="{{TEXT}}">cat focus.txt</tspan></text>
      <text x="56" y="196" fill="{{VIOLET}}">&#8594; <tspan fill="{{MUTED}}">AI &amp; agentic systems</tspan></text>
      <text x="56" y="218" fill="{{VIOLET}}">&#8594; <tspan fill="{{MUTED}}">secure, scalable software</tspan></text>
      <text x="56" y="240" fill="{{VIOLET}}">&#8594; <tspan fill="{{MUTED}}">products with real-world impact</tspan></text>
      <text x="56" y="276" fill="{{SKY}}">$ <tspan fill="{{TEXT}}">./mission --now</tspan></text>
      <text x="56" y="302" fill="{{SKY}}">[&#9632;&#9632;&#9632;&#9632;&#9632;&#9632;&#9632;&#9632;&#9632;&#9632;] <tspan fill="{{MUTED}}">shipping meaningful work</tspan></text>
      <rect x="372" y="288" width="9" height="18" fill="{{SKY}}"><animate attributeName="opacity" values="1;0;1" dur="1.2s" repeatCount="indefinite"/></rect>
    </g>
  </g>
</svg>
'@

# ---------------------------------------------------------------------------
# Philosophy marquee
# ---------------------------------------------------------------------------
$marqueeTemplate = @'
<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="96" viewBox="0 0 1200 96" role="img" aria-label="Think. Build. Innovate. Transform.">
  <defs>
    <linearGradient id="glass" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="{{GLASS1}}"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="{{GLASS2}}"/></linearGradient>
    <linearGradient id="stroke" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{{SKY}}" stop-opacity="0.65"/><stop offset="0.5" stop-color="{{BLUE}}" stop-opacity="0.35"/><stop offset="1" stop-color="{{VIOLET}}" stop-opacity="0.65"/></linearGradient>
    <linearGradient id="text" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="{{SKY}}"/><stop offset="0.5" stop-color="{{TEXT}}"/><stop offset="1" stop-color="{{VIOLET}}"/></linearGradient>
    <clipPath id="pill"><rect x="20" y="16" width="1160" height="64" rx="32"/></clipPath>
  </defs>
  <rect x="20" y="16" width="1160" height="64" rx="32" fill="url(#glass)" stroke="url(#stroke)"/>
  <g clip-path="url(#pill)">
    <g font-family="'Bodoni Moda','Didot','Playfair Display',Georgia,serif" font-size="22" letter-spacing="5" fill="url(#text)">
      <animateTransform attributeName="transform" type="translate" from="0 0" to="-1600 0" dur="24s" repeatCount="indefinite"/>
      <text x="40" y="57" textLength="1600" lengthAdjust="spacing">THINK.  BUILD.  INNOVATE.  TRANSFORM.  &#10022;  THINK.  BUILD.  INNOVATE.  TRANSFORM.  &#10022;  THINK.  BUILD.  INNOVATE.  TRANSFORM.  &#10022;</text>
      <text x="1640" y="57" textLength="1600" lengthAdjust="spacing">THINK.  BUILD.  INNOVATE.  TRANSFORM.  &#10022;  THINK.  BUILD.  INNOVATE.  TRANSFORM.  &#10022;  THINK.  BUILD.  INNOVATE.  TRANSFORM.  &#10022;</text>
    </g>
  </g>
</svg>
'@

# ---------------------------------------------------------------------------
# Project tiles
# ---------------------------------------------------------------------------
$projectTemplate = @'
<svg xmlns="http://www.w3.org/2000/svg" width="280" height="280" viewBox="0 0 280 280" role="img" aria-label="{{LABEL}} project icon">
  <defs>
    <linearGradient id="glass" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="{{GLASS1}}"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="{{GLASS2}}"/></linearGradient>
    <linearGradient id="stroke" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{{SKY}}" stop-opacity="0.65"/><stop offset="0.5" stop-color="{{BLUE}}" stop-opacity="0.35"/><stop offset="1" stop-color="{{VIOLET}}" stop-opacity="0.65"/></linearGradient>
    <linearGradient id="accent" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{{SKY}}"/><stop offset="1" stop-color="{{ACCENT}}"/></linearGradient>
    <linearGradient id="shine" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0"/><stop offset="0.5" stop-color="#FFFFFF" stop-opacity="0.14"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>
    <filter id="blur" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="28"/></filter>
    <clipPath id="tile"><rect x="10" y="10" width="260" height="260" rx="36"/></clipPath>
  </defs>
  <g clip-path="url(#tile)">
    <rect x="10" y="10" width="260" height="260" rx="36" fill="url(#glass)" stroke="url(#stroke)"/>
    <circle cx="210" cy="60" r="90" fill="{{ACCENT}}" opacity="0.20" filter="url(#blur)"><animate attributeName="opacity" values="0.14;0.24;0.14" dur="7s" repeatCount="indefinite"/></circle>
    <circle cx="60" cy="220" r="80" fill="{{SKY}}" opacity="0.12" filter="url(#blur)"/>
    <g transform="rotate(18 140 140)"><rect x="-360" y="0" width="200" height="280" fill="url(#shine)"><animateTransform attributeName="transform" type="translate" values="0 0;720 0" dur="9s" repeatCount="indefinite"/></rect></g>
    <g transform="translate(140 120)">
      <g>
        <animateTransform attributeName="transform" type="translate" values="0 0;0 -5;0 0" dur="6s" repeatCount="indefinite"/>
        {{ICON}}
      </g>
    </g>
    <text x="140" y="226" text-anchor="middle" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="12" font-weight="700" letter-spacing="3" fill="{{TEXT}}">{{LABEL}}</text>
    <text x="140" y="248" text-anchor="middle" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="9" letter-spacing="2" fill="{{MUTED}}">{{CATEGORY}}</text>
    <rect x="10" y="10" width="260" height="260" rx="36" fill="none" stroke="url(#stroke)"/>
  </g>
</svg>
'@

$icons = @{
    guraneza = @'
<g fill="none" stroke="url(#accent)" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">
  <path d="M-46 -30 h10 l10 46 h48 l12 -32 h-56"/>
  <path d="M-24 4 h38" stroke="{{VIOLET}}"/>
  <circle cx="-6" cy="30" r="6" fill="{{SKY}}" stroke="none"/>
  <circle cx="30" cy="30" r="6" fill="{{SKY}}" stroke="none"/>
</g>
'@
    essa = @'
<g fill="none" stroke="url(#accent)" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">
  <path d="M-48 -8 L0 -32 L48 -8 L0 16 Z"/>
  <path d="M-28 4 v26 c0 12 56 12 56 0 v-26"/>
  <path d="M48 -8 v34"/>
  <circle cx="48" cy="30" r="4" fill="{{VIOLET}}" stroke="none"/>
</g>
'@
    portfolio = @'
<g fill="none" stroke="url(#accent)" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">
  <rect x="-36" y="-30" width="72" height="48" rx="7"/>
  <path d="M-48 22 h96 l10 12 h-116 z"/>
  <circle cx="-24" cy="-18" r="3" fill="{{SKY}}" stroke="none"/>
  <path d="M-14 -14 l-10 10 l10 10 M14 -14 l10 10 l-10 10"/>
</g>
'@
    ai = @'
<g fill="none" stroke="url(#accent)" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">
  <path d="M-42 -28 h84 a14 14 0 0 1 14 14 v34 a14 14 0 0 1 -14 14 h-38 l-24 18 v-18 h-22 a14 14 0 0 1 -14 -14 v-34 a14 14 0 0 1 14 -14 z"/>
  <path d="M-18 0 h36 M-18 16 h22"/>
  <path d="M38 -46 l4 10 l10 4 l-10 4 l-4 10 l-4 -10 l-10 -4 l10 -4 z" fill="{{VIOLET}}" stroke="none"/>
</g>
'@
}

$projects = @(
    @{ Slug='guraneza';  Label='GURANEZA';  Category='MERN MARKETPLACE'; Accent=$dark.VIOLET },
    @{ Slug='essa';      Label='ESSA SMS';  Category='SCHOOL PLATFORM';  Accent=$dark.SKY },
    @{ Slug='portfolio'; Label='PORTFOLIO'; Category='MAC OS EXPERIENCE';Accent=$dark.VIOLET },
    @{ Slug='ai';        Label='AI CHAT HUB'; Category='AI CHAT PLATFORM'; Accent=$dark.SKY }
)

# ---------------------------------------------------------------------------
# Divider + footer
# ---------------------------------------------------------------------------
$dividerTemplate = @'
<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="28" viewBox="0 0 1200 28" role="img" aria-label="Decorative divider">
  <defs><linearGradient id="line" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="{{SKY}}" stop-opacity="0"/><stop offset="0.35" stop-color="{{SKY}}" stop-opacity="0.7"/><stop offset="0.65" stop-color="{{VIOLET}}" stop-opacity="0.7"/><stop offset="1" stop-color="{{VIOLET}}" stop-opacity="0"/></linearGradient></defs>
  <line x1="40" y1="14" x2="560" y2="14" stroke="url(#line)" stroke-width="1.5"/>
  <line x1="640" y1="14" x2="1160" y2="14" stroke="url(#line)" stroke-width="1.5"/>
  <circle cx="600" cy="14" r="16" fill="{{SKY}}" opacity="0.10"/>
  <path d="M600 5 L609 14 L600 23 L591 14 Z" fill="{{SKY}}"/>
</svg>
'@

$footerTemplate = @'
<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="220" viewBox="0 0 1200 220" role="img" aria-label="Closing banner for Mukeshimana Kevin">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{{BG1}}"/><stop offset="1" stop-color="{{BG2}}"/></linearGradient>
    <linearGradient id="glass" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="{{GLASS1}}"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="{{GLASS2}}"/></linearGradient>
    <linearGradient id="stroke" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{{SKY}}" stop-opacity="0.65"/><stop offset="0.5" stop-color="{{BLUE}}" stop-opacity="0.35"/><stop offset="1" stop-color="{{VIOLET}}" stop-opacity="0.65"/></linearGradient>
    <linearGradient id="accent" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="{{SKY}}"/><stop offset="0.5" stop-color="{{BLUE}}"/><stop offset="1" stop-color="{{VIOLET}}"/></linearGradient>
    <linearGradient id="shine" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0"/><stop offset="0.5" stop-color="#FFFFFF" stop-opacity="0.16"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>
    <filter id="blur60" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="60"/></filter>
    <clipPath id="frame"><rect x="0" y="0" width="1200" height="220" rx="28"/></clipPath>
    <clipPath id="panel"><rect x="40" y="30" width="1120" height="160" rx="28"/></clipPath>
  </defs>
  <g clip-path="url(#frame)">
    <rect width="1200" height="220" fill="url(#bg)"/>
    <circle cx="1000" cy="40" r="180" fill="{{VIOLET}}" opacity="0.22" filter="url(#blur60)"/>
    <circle cx="200" cy="200" r="200" fill="{{SKY}}" opacity="0.14" filter="url(#blur60)"/>
    <rect x="40" y="30" width="1120" height="160" rx="28" fill="url(#glass)" stroke="url(#stroke)"/>
    <g clip-path="url(#panel)"><g transform="rotate(14 600 110)"><rect x="-200" y="0" width="220" height="220" fill="url(#shine)"><animateTransform attributeName="transform" type="translate" values="0 0;1600 0" dur="8s" repeatCount="indefinite"/></rect></g></g>
    <text x="600" y="94" text-anchor="middle" font-family="'Bodoni Moda','Didot','Playfair Display',Georgia,serif" font-size="34" font-weight="700" fill="{{TEXT}}">LET'S BUILD SOMETHING MEANINGFUL</text>
    <text x="600" y="132" text-anchor="middle" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="11" font-weight="700" letter-spacing="6" fill="{{SKY}}">THINK &#183; BUILD &#183; INNOVATE &#183; TRANSFORM</text>
    <text x="600" y="162" text-anchor="middle" font-family="'Inter','Segoe UI',Arial,sans-serif" font-size="11" letter-spacing="2" fill="{{MUTED}}">MUKESHIMANA KEVIN &#183; KIGALI, RWANDA</text>
    <rect x="40" y="190" width="1120" height="2" rx="1" fill="url(#accent)" opacity="0.7"/>
  </g>
</svg>
'@

# ---------------------------------------------------------------------------
# Avatar (real photo, circular glass frame)
# ---------------------------------------------------------------------------
Add-Type -AssemblyName System.Drawing
$tempJpg = Join-Path $env:TEMP 'kevin-avatar-360.jpg'
$src = [System.Drawing.Image]::FromFile($kevin)
$bmp = New-Object System.Drawing.Bitmap 360, 360
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.DrawImage($src, 0, 0, 360, 360)
$jpeg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters 1
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality, [long]92)
$bmp.Save($tempJpg, $jpeg, $ep)
$g.Dispose(); $bmp.Dispose(); $src.Dispose()
$b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($tempJpg))
Remove-Item $tempJpg -Force -ErrorAction SilentlyContinue

$avatarTemplate = @'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="320" viewBox="0 0 320 320" role="img" aria-label="Portrait of Mukeshimana Kevin, Kevin The Cyber Coder">
  <defs>
    <clipPath id="clip"><circle cx="160" cy="160" r="128"/></clipPath>
    <linearGradient id="ring" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#38BDF8"/><stop offset="0.5" stop-color="#2563EB"/><stop offset="1" stop-color="#8B5CF6"/></linearGradient>
    <filter id="glow" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="12" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  </defs>
  <circle cx="160" cy="160" r="150" fill="#38BDF8" opacity="0.12" filter="url(#glow)"/>
  <circle cx="160" cy="160" r="140" fill="none" stroke="url(#ring)" stroke-width="5"/>
  <circle cx="160" cy="160" r="132" fill="#0B1226"/>
  <image href="data:image/jpeg;base64,{{B64}}" x="32" y="32" width="256" height="256" clip-path="url(#clip)" preserveAspectRatio="xMidYMid slice"/>
  <circle cx="160" cy="160" r="132" fill="none" stroke="#FFFFFF" stroke-opacity="0.22" stroke-width="1.5"/>
  <g><animateTransform attributeName="transform" type="rotate" from="0 160 160" to="360 160 160" dur="18s" repeatCount="indefinite"/><circle cx="160" cy="160" r="144" fill="none" stroke="#38BDF8" stroke-width="2" stroke-dasharray="22 883" stroke-linecap="round" opacity="0.9"/></g>
  <circle cx="270" cy="270" r="28" fill="#0B1226" stroke="#38BDF8" stroke-opacity="0.45" stroke-width="2"/>
  <text x="270" y="279" text-anchor="middle" font-family="'Bodoni Moda','Didot','Playfair Display',Georgia,serif" font-size="24" font-weight="700" fill="#38BDF8">K</text>
</svg>
'@

# ---------------------------------------------------------------------------
# Generate everything
# ---------------------------------------------------------------------------
Write-Host 'Generating glass assets...'

foreach ($theme in @(@{Name='dark'; Palette=$dark}, @{Name='light'; Palette=$light})) {
    $name = $theme.Name
    $p = $theme.Palette

    Write-Svg "hero-$name.svg"     (Render $heroTemplate $p)
    Write-Svg "terminal-$name.svg" (Render $terminalTemplate $p)
    Write-Svg "marquee-$name.svg"  (Render $marqueeTemplate $p)
    Write-Svg "divider-$name.svg"  (Render $dividerTemplate $p)
    Write-Svg "footer-$name.svg"   (Render $footerTemplate $p)

    foreach ($project in $projects) {
        $icon = Render $icons[$project.Slug] $p
        $map = $p.Clone()
        $map['ICON'] = $icon
        $map['LABEL'] = $project.Label
        $map['CATEGORY'] = $project.Category
        $map['ACCENT'] = $project.Accent
        Write-Svg "project-$($project.Slug)-$name.svg" (Render $projectTemplate $map)
    }
}

$avatarSvg = $avatarTemplate.Replace('{{B64}}', $b64)
Write-Svg 'avatar.svg' $avatarSvg

Write-Host 'Done.'

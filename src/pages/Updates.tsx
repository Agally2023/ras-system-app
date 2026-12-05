import { useCallback, useEffect, useState } from 'react'

// Updates: which build this device runs, whether a newer one exists, and where to get it. The same tab is in the
// web app, the Windows app and the Android app. The web app updates itself when reloaded; the Windows and Android
// apps are updated by installing the newest installer over the old one (settings and data are kept in the cloud).

declare const __APP_SHA__: string
declare const __APP_TIME__: string
const SHA = typeof __APP_SHA__ !== 'undefined' ? __APP_SHA__ : 'dev'
const BUILT = typeof __APP_TIME__ !== 'undefined' ? __APP_TIME__ : ''
const REPO = 'Agally2023/ras-system-app'
const API = `https://api.github.com/repos/${REPO}`
const REL = `https://github.com/${REPO}/releases/download/latest`

type Asset = { name: string; size: number; updated_at: string }
type Commit = { sha: string; commit: { message: string; committer: { date: string } } }

const platform = (): 'android' | 'windows' | 'web' => {
  const w = window as any, ua = navigator.userAgent
  if (w.Capacitor?.isNativePlatform?.() || /; wv\)/.test(ua)) return 'android'
  if (/Electron/i.test(ua)) return 'windows'
  return 'web'
}
const when = (s?: string) => (s ? new Date(s).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' }) : 'unknown')
const mb = (n: number) => `${(n / 1048576).toFixed(1)} MB`

const CSS = `
.up-g{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:12px;margin-top:12px}
.up-c{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:14px;display:flex;flex-direction:column;gap:6px}
.up-c.me{border:2px solid var(--acc)}
.up-c h3{margin:0;display:flex;justify-content:space-between;gap:8px;align-items:center}
.up-tag{font-size:11px;font-weight:700;padding:2px 8px;border-radius:10px;background:var(--acc);color:#fff}
.up-c a.btn,.up-c button{text-align:center;text-decoration:none;padding:9px 12px;border-radius:8px;border:1px solid var(--acc);background:var(--acc);color:#fff;font-weight:600;cursor:pointer;margin-top:auto}
.up-c a.btn.ghost{background:transparent;color:var(--ink)}
.up-st{display:flex;gap:10px;align-items:center;flex-wrap:wrap}
.up-pill{padding:3px 10px;border-radius:12px;font-weight:700;font-size:13px;color:#fff}
.up-pill.ok{background:var(--ok)}.up-pill.new{background:#d9822b}.up-pill.err{background:var(--mute)}
.up-log{list-style:none;margin:8px 0 0;padding:0}.up-log li{display:flex;gap:10px;padding:7px 0;border-top:1px solid var(--line)}
.up-log time{color:var(--mute);font-size:12px;min-width:112px}
`

export default function Updates() {
  const me = platform()
  const [latest, setLatest] = useState<Commit | null>(null)
  const [log, setLog] = useState<Commit[]>([])
  const [assets, setAssets] = useState<Asset[]>([])
  const [err, setErr] = useState('')
  const [busy, setBusy] = useState(false)
  const [checked, setChecked] = useState('')

  const check = useCallback(async () => {
    setBusy(true); setErr('')
    try {
      const [c, r] = await Promise.all([fetch(`${API}/commits?sha=main&per_page=30`), fetch(`${API}/releases/tags/latest`)])
      if (!c.ok) throw new Error(`GitHub answered ${c.status}`)
      const commits: Commit[] = await c.json()
      setLog(commits.filter(x => !/^Merge pull request/.test(x.commit.message)).slice(0, 12))
      setLatest(commits[0] ?? null)
      if (r.ok) setAssets((await r.json()).assets ?? [])
      setChecked(new Date().toLocaleTimeString())
    } catch (e: any) { setErr(e?.message === 'Failed to fetch' ? 'Could not reach GitHub. Check your internet or Wi-Fi.' : String(e?.message ?? e)) }
    setBusy(false)
  }, [])
  useEffect(() => { check() }, [check])

  const dev = SHA === 'dev'
  const current = !!latest && !dev && latest.sha === SHA
  const asset = (n: string) => assets.find(a => a.name === n)
  const stale = (n: string) => { const a = asset(n); return !!(a && latest && new Date(a.updated_at) < new Date(latest.commit.committer.date)) }
  const building = stale('RAS-Hatchery.apk') || stale('RAS-Hatchery-Setup.exe')
  const state: 'ok' | 'new' | 'err' = err || !latest ? 'err' : current ? 'ok' : 'new'

  const Card = ({ id, title, text, children }: { id: string; title: string; text: string; children: any }) => (
    <div className={`up-c ${me === id ? 'me' : ''}`}>
      <h3>{title}{me === id && <span className="up-tag">This device</span>}</h3>
      <small className="note">{text}</small>
      {children}
    </div>
  )

  return (
    <div className="wrap">
      <style>{CSS}</style>
      <div className="panel">
        <h2 style={{ margin: 0 }}>Updates</h2>
        <div className="up-st" style={{ margin: '8px 0' }}>
          <span className={`up-pill ${state}`}>{state === 'ok' ? 'Up to date' : state === 'new' ? 'Update available' : 'Not checked'}</span>
          <button className="ghost" disabled={busy} onClick={check}>{busy ? 'Checking...' : 'Check for updates'}</button>
          {checked && <small className="note">Checked at {checked}</small>}
        </div>
        {err && <p className="note">{err}</p>}
        <p style={{ margin: '4px 0' }}>This device runs build <b>{dev ? 'development' : SHA.slice(0, 7)}</b>{BUILT && <> from {when(BUILT)}</>} ({me === 'android' ? 'Android app' : me === 'windows' ? 'Windows app' : 'web app'}).</p>
        {latest && <p style={{ margin: '4px 0' }}>Newest build: <b>{latest.sha.slice(0, 7)}</b> from {when(latest.commit.committer.date)}.</p>}
        {state === 'new' && me === 'web' && <p className="note">Reload this page to get the newest web version.</p>}
        {state === 'new' && me !== 'web' && <p className="note">Download the newest {me === 'android' ? 'APK' : 'installer'} below and install it over this app. Your data is kept in the cloud, so nothing is lost.</p>}
        {building && <p className="note">A new installer is still being built (about 5 minutes after a change). If the file below is older than the newest build, check again shortly.</p>}
      </div>

      <div className="up-g">
        <Card id="web" title="Web app" text="Opens in any browser. Always the newest version once you reload.">
          <button onClick={() => location.reload()}>Reload now</button>
        </Card>
        <Card id="windows" title="Windows app" text={asset('RAS-Hatchery-Setup.exe') ? `Installer ${mb(asset('RAS-Hatchery-Setup.exe')!.size)}, updated ${when(asset('RAS-Hatchery-Setup.exe')!.updated_at)}.` : 'Run the installer to install or update.'}>
          <a className="btn" href={`${REL}/RAS-Hatchery-Setup.exe`} target="_blank" rel="noopener">Download for Windows</a>
        </Card>
        <Card id="android" title="Android app" text={asset('RAS-Hatchery.apk') ? `APK ${mb(asset('RAS-Hatchery.apk')!.size)}, updated ${when(asset('RAS-Hatchery.apk')!.updated_at)}. Open it on the phone; allow installs from this source if asked.` : 'Open the APK on the phone to install or update.'}>
          <a className="btn" href={`${REL}/RAS-Hatchery.apk`} target="_blank" rel="noopener">Download for Android</a>
        </Card>
        <Card id="plc" title="Studio 5000 program" text="PLC program for Rockwell Studio 5000 Logix Designer, generated from this project. Re-download after the limits or tags change.">
          <a className="btn" href={`https://raw.githubusercontent.com/${REPO}/main/plc/studio5000/RAS_Hatchery.L5X`} target="_blank" rel="noopener">Download .L5X</a>
          <a className="btn ghost" href={`https://github.com/${REPO}/tree/main/plc/studio5000`} target="_blank" rel="noopener">I/O list and import steps</a>
        </Card>
      </div>

      <div className="panel" style={{ marginTop: 12 }}>
        <h3 style={{ margin: 0 }}>What changed</h3>
        {log.length === 0 && <small className="note">{err ? 'Not available offline.' : 'Loading...'}</small>}
        <ul className="up-log">
          {log.map(c => (
            <li key={c.sha}><time>{when(c.commit.committer.date)}</time><span>{c.commit.message.split('\n')[0]}</span></li>
          ))}
        </ul>
      </div>
    </div>
  )
}

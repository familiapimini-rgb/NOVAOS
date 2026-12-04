// NOVA Glass — original NOVAOS desktop theme.
// It uses the native Wayland/QuickJS/React SDK as an engine, not the upstream Flow theme.
import {
  startShell, View, Text, Image, Layer, ScrollView, TextInput, ThemeProvider,
  useSettings, useWindows, configureWindows, getApp, wm, AppHost, WindowShell,
  windowTitle, windowIcon, windowAccent, useWindowButtons, useAppMenus, windowMenuItems, useLauncherApps, launchApp,
  screenDisplays, screen, mainDisplay, useClock, formatTime, solidOver, session,
  useDockEntries, dockActivate, dockMenu, dockPrefs, dock, DOCK_LAUNCHER,
  DesktopWidgets, PowerDialog, addListener, t as tr,
} from '@lordos/sdk';
import { apps } from '@lordos/apps';
import { useEffect, useRef, useState } from 'react';
import { makeTheme } from './tokens.js';
import { ControlCenter as NovaControlCenter } from './components/ControlCenter.jsx';
import { NotificationCenter as NovaNotificationCenter } from './components/NotificationCenter.jsx';

const BAR_H = 32;
const DOCK_H = 76;
const TITLE_H = 42;
const NOVA_SHELL_BUILD_ID = 'NOVA_NATIVE_SHELL_1';
const DOCK_ORDER = ['files', 'terminal', 'calculator', 'settings', 'about'];

const workAreaFor = (d) => ({
  x: d.x,
  y: d.y + (d.main ? BAR_H : 0),
  w: d.w,
  h: d.h - (d.main ? BAR_H + DOCK_H : 0),
});
configureWindows({ apps, workArea: workAreaFor, chrome: { w: 2, h: TITLE_H + 2 }, snap: true });

function NovaMark({ size = 18 }) {
  return (
    <View style={{ width: size, height: size, borderRadius: size * .34, alignItems: 'center', justifyContent: 'center',
      background: 'linear-gradient(145deg, #8de9ef, #4a91d5)', boxShadow: '0 2px 12px rgba(70,180,220,.34)' }}>
      <Text style={{ fontSize: size * .57, lineHeight: size, fontWeight: 700, color: '#10263a' }}>N</Text>
    </View>
  );
}

function ActionButton({ t, label, onClick, active = false }) {
  const [hover, setHover] = useState(false);
  return (
    <View onMouseEnter={() => setHover(true)} onMouseLeave={() => setHover(false)}
      onClick={onClick}
      style={{ height: 28, paddingHorizontal: 10, borderRadius: 9, justifyContent: 'center',
        backgroundColor: active ? t.menuHover : hover ? t.hover : 'transparent' }}>
      <Text style={{ fontSize: 12, fontWeight: active ? 600 : 500, color: t.text }}>{label}</Text>
    </View>
  );
}

function GlassMenu({ t, at, items, onClose }) {
  const W = 252;
  const rows = [];
  const flatten = (list) => {
    for (const item of list || []) {
      if (item === '-' || item == null) rows.push(null);
      else if (item.submenu) { rows.push({ ...item, header: true }); flatten(item.submenu); }
      else rows.push(item);
    }
  };
  flatten(items);
  const height = Math.min(rows.length * 29 + 12, Math.max(180, screen.height - 100));
  const left = Math.max(8, Math.min(at.x, screen.width - W - 8));
  const top = Math.max(8, Math.min(at.y, screen.height - height - 8));
  return (
    <Layer name="popover">
      <View onMouseDown={onClose} style={{ position: 'absolute', left: 0, top: 0, right: 0, bottom: 0 }} />
      <View onMouseDown={(e) => e.stopPropagation()}
        style={{ position: 'absolute', left, top, width: W, maxHeight: height, padding: 6, borderRadius: 14,
          backgroundColor: t.menuBg, backdropFilter: t.blur ? `blur(${t.blur}px)` : undefined,
          border: `1px solid ${t.windowBorder}`, boxShadow: t.shadow, overflow: 'hidden' }}>
        <ScrollView style={{ height: Math.max(100, height - 12) }}>
          {rows.map((item, i) => item === null
            ? <View key={i} style={{ height: 1, marginVertical: 5, backgroundColor: t.separator }} />
            : <MenuRow key={i} t={t} item={item} close={onClose} />)}
        </ScrollView>
      </View>
    </Layer>
  );
}

function MenuRow({ t, item, close }) {
  const [hover, setHover] = useState(false);
  const disabled = !!item.disabled || !!item.header;
  return (
    <View onMouseEnter={() => setHover(true)} onMouseLeave={() => setHover(false)}
      onClick={() => { if (disabled) return; close(); item.onClick?.(); }}
      style={{ height: 28, paddingHorizontal: 9, borderRadius: 8, flexDirection: 'row',
        alignItems: 'center', gap: 8, backgroundColor: hover && !disabled ? t.menuHover : 'transparent' }}>
      <Text style={{ width: 16, fontSize: 12, color: t.accent }}>{item.checked ? '✓' : ''}</Text>
      <Text style={{ flex: 1, fontSize: 12, color: disabled ? t.textDim : t.text, fontWeight: item.header ? 600 : 400 }}>{item.label}</Text>
      {item.hint ? <Text style={{ fontSize: 10, color: t.textDim }}>{item.hint}</Text> : null}
    </View>
  );
}

const WINDOW_LIGHTS = {
  close: { color: '#ff5f57', glyph: '×', action: (id) => wm.close(id) },
  minimize: { color: '#febc2e', glyph: '−', action: (id) => wm.minimize(id) },
  maximize: { color: '#28c840', glyph: '+', action: (id) => wm.toggleMaximize(id) },
};

function TrafficLights({ t, win, focused, order, size }) {
  const [hover, setHover] = useState(false);
  return (
    <View onMouseEnter={() => setHover(true)} onMouseLeave={() => setHover(false)}
      style={{ flexDirection: 'row', alignItems: 'center', gap: Math.max(6, size * .55), paddingHorizontal: 5 }}>
      {order.map((name) => {
        const light = WINDOW_LIGHTS[name];
        if (!light) return null;
        return (
          <View key={name} onMouseDown={(e) => e.stopPropagation()}
            onClick={() => light.action(win.id)}
            style={{ width: size, height: size, borderRadius: size / 2, alignItems: 'center', justifyContent: 'center',
              backgroundColor: focused || hover ? light.color : t.lightOff,
              border: '1px solid rgba(0,0,0,.16)' }}>
            {hover ? <Text style={{ color: 'rgba(30,30,30,.78)', fontSize: size * .82, fontWeight: 700, lineHeight: size }}>{light.glyph}</Text> : null}
          </View>
        );
      })}
    </View>
  );
}

function NovaWindow({ t, win, focused }) {
  const app = getApp(win.id);
  const { atStart, order, px } = useWindowButtons(true);
  const bar = px(TITLE_H);
  const buttonSize = px(13);
  const [menu, setMenu] = useState(null);
  const appMenus = useAppMenus(win.id) || [];
  const windowItems = [
    ...appMenus.map((m) => ({ label: m.label, submenu: m.items })),
    { label: 'Window', submenu: windowMenuItems(win.id) },
  ];
  const frame = {
    borderRadius: win.maximized || win.fullscreen ? 0 : 12,
    overflow: 'hidden',
    backgroundColor: app?.transparent ? 'transparent' : t.windowBg,
    border: `1px solid ${app?.transparent ? solidOver(t.windowBorder, t.titleBg) : t.windowBorder}`,
    boxShadow: focused ? '0 24px 56px rgba(0,0,0,.42)' : '0 10px 30px rgba(0,0,0,.28)',
  };
  if (win.args?.csd || app?.ownFrame) {
    return (
      <WindowShell win={win} onMouseDown={() => wm.focus(win.id)} style={frame}>
        <AppHost id={win.id} focused={focused} />
        {win.windowMenu ? <GlassMenu t={t} at={win.windowMenu} items={windowMenuItems(win.id)} onClose={() => wm.closeWindowMenu(win.id)} /> : null}
      </WindowShell>
    );
  }
  const Icon = windowIcon(win);
  const accent = windowAccent(win);
  return (
    <WindowShell win={win} onMouseDown={() => wm.focus(win.id)} style={frame}>
      <View onMouseDown={(e) => { if (!e.button) wm.beginMove(win.id); }}
        onDoubleClick={() => wm.toggleMaximize(win.id)}
        onContextMenu={(e) => setMenu({ x: e.x, y: e.y })}
        style={{ height: bar, flexDirection: 'row', alignItems: 'center', gap: 10, paddingHorizontal: 10,
          backgroundColor: t.titleBg, borderBottom: `1px solid ${t.separator}` }}>
        {atStart ? <TrafficLights t={t} win={win} focused={focused} order={order} size={buttonSize} /> : <View style={{ width: buttonSize * 3 + 22 }} />}
        <View style={{ flex: 1, minWidth: 0, alignItems: 'center', justifyContent: 'center', flexDirection: 'row', gap: 7 }}>
          {Icon ? <Icon size={15} /> : null}
          <Text style={{ fontSize: 12, fontWeight: 600, color: focused ? t.text : t.textDim,
            whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{windowTitle(win)}</Text>
        </View>
        {atStart ? <View style={{ width: buttonSize * 3 + 22 }} /> :
          <TrafficLights t={t} win={win} focused={focused} order={order} size={buttonSize} />}
        <ActionButton t={t} label="⋯" onClick={() => setMenu({ x: screen.width - 270, y: 48 })} />
      </View>
      {app?.transparent ? <View style={{ height: 1, backgroundColor: solidOver(t.separator, t.titleBg) }} /> : <View style={{ height: 1, backgroundColor: t.separator }} />}
      <View style={{ flex: 1 }}><AppHost id={win.id} focused={focused} /></View>
      {accent ? <View style={{ position: 'absolute', left: 0, right: 0, top: 0, height: 3, backgroundColor: accent, pointerEvents: 'none' }} /> : null}
      {menu ? <GlassMenu t={t} at={menu} items={windowItems} onClose={() => setMenu(null)} /> : null}
    </WindowShell>
  );
}

function NovaDock({ t, entries, onLauncher }) {
  const [desktopSettings] = useSettings();
  const prefs = dockPrefs({ ...desktopSettings, dockAutohide: desktopSettings.dockAutohide ?? true });
  const [shown, setShown] = useState(!prefs.dockAutohide);
  const [hover, setHover] = useState(false);
  const [mouseX, setMouseX] = useState(-9999);
  const [dockContext, setDockContext] = useState(null);
  const [dragging, setDragging] = useState(null);
  const hoverRef = useRef(false);
  const dragRef = useRef(null);
  const draggedRef = useRef(false);
  const hideTimer = useRef(null);
  hoverRef.current = hover;
  useEffect(() => addListener('pointermove', (e) => {
    if (!prefs.dockAutohide) { setShown(true); return; }
    if (e.y >= screen.height - 3) {
      if (hideTimer.current) clearTimeout(hideTimer.current);
      setShown(true);
      setMouseX(e.x);
    } else if (!hoverRef.current && e.y < screen.height - DOCK_H - 18) {
      if (hideTimer.current) clearTimeout(hideTimer.current);
      hideTimer.current = setTimeout(() => setShown(false), 240);
    }
  }), [prefs.dockAutohide]);
  useEffect(() => () => { if (hideTimer.current) clearTimeout(hideTimer.current); }, []);
  const n = entries.length;
  const baseSize = prefs.dockSize || 54;
  const maxSize = prefs.dockMagnify ? (prefs.dockMagnifySize || baseSize) : baseSize;
  const itemW = Math.max(42, Math.min(74, baseSize + 2));
  const totalW = Math.min(screen.width - 24, Math.max(230, n * (itemW + 7) + 20));
  const left = (screen.width - totalW) / 2;
  useEffect(() => {
    const offMove = addListener('pointermove', (e) => {
      const d = dragRef.current;
      if (!d) return;
      if (!d.active && Math.abs(e.x - d.x0) + Math.abs(e.y - d.y0) < 7) return;
      d.active = true;
      const slot = Math.round((e.x - left - 10) / (itemW + 7));
      d.target = Math.max(0, Math.min(entries.length - 1, slot));
      setDragging(d.id);
    });
    const offUp = addListener('pointerup', () => {
      const d = dragRef.current;
      dragRef.current = null;
      if (d?.active) { dock.move(d.id, d.target); draggedRef.current = true; }
      setDragging(null);
    });
    return () => { offMove(); offUp(); };
  }, [entries.length, left, itemW]);
  return (
    <View onMouseEnter={() => { setHover(true); setShown(true); }}
      onMouseMove={(e) => setMouseX(e.x)}
      onMouseLeave={() => {
        setHover(false); setMouseX(-9999);
        if (prefs.dockAutohide) {
          if (hideTimer.current) clearTimeout(hideTimer.current);
          hideTimer.current = setTimeout(() => setShown(false), 260);
        }
      }}
      style={{ position: 'absolute', left, bottom: 10, width: totalW, height: 66, flexDirection: 'row',
        justifyContent: 'center', alignItems: 'center', gap: 7, paddingHorizontal: 10,
        borderRadius: 19, backgroundColor: t.dockBg, backdropFilter: t.blur ? `blur(${t.blur + 7}px)` : undefined,
        border: `1px solid ${t.dockBorder}`, boxShadow: '0 12px 38px rgba(0,0,0,.28)',
        opacity: shown ? 1 : 0, transform: `translateY(${shown ? 0 : 72}px)`,
        pointerEvents: shown ? 'auto' : 'none' }}>
      {entries.map((entry, i) => {
        const Icon = entry.Icon;
        const center = left + 10 + i * (itemW + 7) + itemW / 2;
        const proximity = Math.max(0, 1 - Math.abs(mouseX - center) / 115);
        const size = baseSize + (maxSize - baseSize) * proximity;
        return (
          <View key={entry.id} onMouseEnter={() => setMouseX(center)} onMouseDown={(e) => {
            if (e.button === 0) { draggedRef.current = false; dragRef.current = { id: entry.id, x0: e.x, y0: e.y, target: i, active: false }; }
          }} onClick={() => {
            if (draggedRef.current) { draggedRef.current = false; return; }
            if (dragging === entry.id) return;
            if (entry.launcher) onLauncher(); else dockActivate(entry);
          }} onContextMenu={(e) => { e.stopPropagation(); setDockContext({ entry, at: { x: e.x, y: e.y } }); }}
            style={{ width: itemW, height: 62, alignItems: 'center', justifyContent: 'center',
              opacity: dragging === entry.id ? 0.55 : 1,
              transform: `translateY(${-Math.max(0, size - baseSize) * .34}px)` }}>
            <View style={{ width: size, height: size, alignItems: 'center', justifyContent: 'center' }}>
              {Icon ? <Icon size={size} /> : <NovaMark size={size} />}
            </View>
            {entry.running ? <View style={{ width: 4, height: 4, borderRadius: 2, marginTop: 1, backgroundColor: t.accent }} /> : null}
          </View>
        );
      })}
      {dockContext ? <GlassMenu t={t} at={dockContext.at} items={dockMenu(dockContext.entry)} onClose={() => setDockContext(null)} /> : null}
    </View>
  );
}

function Launcher({ t, appsList, onOpen, onClose }) {
  const [query, setQuery] = useState('');
  const q = query.trim().toLowerCase();
  const list = appsList.filter((a) => !q || a.name.toLowerCase().includes(q)).slice(0, 240);
  return (
    <View onMouseDown={onClose} style={{ position: 'absolute', left: 0, top: 0, right: 0, bottom: 0,
      alignItems: 'center', backgroundColor: 'rgba(5,13,24,.42)', backdropFilter: t.blur ? 'blur(24px)' : undefined }}>
      <View onMouseDown={(e) => e.stopPropagation()} style={{ width: Math.min(760, screen.width - 40), marginTop: 54,
        padding: 22, borderRadius: 24, backgroundColor: t.panelBg, border: `1px solid ${t.windowBorder}`,
        boxShadow: t.shadow }}>
        <Text style={{ fontSize: 23, fontWeight: 600, color: t.text, textAlign: 'center' }}>NOVA Apps</Text>
        <View style={{ marginTop: 16 }}>
          <TextInput value={query} onChange={setQuery} placeholder="Search applications…" autoFocus
            style={{ height: 38, borderRadius: 12, paddingHorizontal: 14, backgroundColor: t.inputBg,
              border: `1px solid ${t.separator}`, color: t.text }} />
        </View>
        <ScrollView style={{ marginTop: 14, height: Math.min(screen.height - 210, 520) }}>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', justifyContent: 'center', gap: 20, padding: 12 }}>
            {list.map((app) => (
              <View key={app.id} onClick={() => { onOpen(app.id); onClose(); }}
                style={{ width: 104, height: 92, alignItems: 'center', justifyContent: 'center', gap: 7,
                  borderRadius: 14, backgroundColor: 'transparent' }}>
                {app.Icon ? <app.Icon size={42} /> : <NovaMark size={42} />}
                <Text style={{ maxWidth: 96, fontSize: 11, color: t.text, textAlign: 'center',
                  whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{app.name}</Text>
              </View>
            ))}
          </View>
          {!list.length && <Text style={{ color: t.textDim, textAlign: 'center' }}>No applications found</Text>}
        </ScrollView>
        <View style={{ alignItems: 'center', marginTop: 10 }}>
          <ActionButton t={t} label="Close" onClick={onClose} />
        </View>
      </View>
    </View>
  );
}

function MenuBar({ t, onLauncher, onControl, onNotifications, notificationsOpen, focused, windows }) {
  const clock = useClock((d) => formatTime(d), 1000);
  const menus = useAppMenus(focused) || [];
  const active = windows.find((w) => w.id === focused);
  const [open, setOpen] = useState(null);
  const m = mainDisplay();
  return (
    <>
      <View style={{ position: 'absolute', left: m.x, top: m.y, width: m.w, height: BAR_H,
        flexDirection: 'row', alignItems: 'center', paddingHorizontal: 10, gap: 7,
        backgroundColor: t.panelBg, backdropFilter: t.blur ? `blur(${t.blur}px)` : undefined,
        borderBottom: `1px solid ${t.separator}` }}>
        <View onClick={() => setOpen((v) => v?.index === 'system' ? null : ({
          index: 'system', x: 8, y: BAR_H + 4, items: [
            { label: 'About NOVAOS', onClick: () => wm.open('about') },
            { label: 'System Settings', onClick: () => wm.open('settings') },
            { label: 'Applications', onClick: onLauncher },
            '-',
            { label: 'Force Quit', onClick: () => wm.open('forcequit') },
            { label: 'Log Out…', onClick: () => session.quit() },
            ...(session.canPower() ? [
              { label: 'Restart…', onClick: () => session.restart() },
              { label: 'Shut Down…', onClick: () => session.shutdown() },
            ] : []),
          ],
        }))} style={{ flexDirection: 'row', alignItems: 'center', gap: 7, paddingHorizontal: 7 }}>
          <NovaMark size={17} />
          <Text style={{ fontSize: 12, fontWeight: 700, color: t.text }}>NOVA</Text>
        </View>
        <Text style={{ color: t.textDim }}>•</Text>
        <ActionButton t={t} label="Applications" onClick={onLauncher} />
        {active ? <Text style={{ fontSize: 12, fontWeight: 600, color: t.textDim, paddingHorizontal: 4 }}>{windowTitle(active)}</Text> : null}
        {menus.slice(0, 5).map((item, i) => (
          <ActionButton key={i} t={t} label={item.label}
            active={open?.index === i}
            onClick={() => setOpen((v) => v?.index === i ? null : { index: i, x: 180 + i * 90, y: BAR_H + 4, items: item.items })} />
        ))}
        <View style={{ flex: 1 }} />
        <ActionButton t={t} label="⌁" onClick={onControl} />
        <ActionButton t={t} label="◉" active={notificationsOpen} onClick={onNotifications} />
        <Text style={{ fontSize: 12, fontWeight: 600, color: t.text, paddingHorizontal: 8 }}>{clock}</Text>
      </View>
      {open ? <GlassMenu t={t} at={open} items={open.items} onClose={() => setOpen(null)} /> : null}
    </>
  );
}

function Desktop() {
  const [s] = useSettings();
  const t = makeTheme(s);
  const { windows, visible, focused } = useWindows();
  const launcherApps = useLauncherApps();
  const [launcher, setLauncher] = useState(false);
  const [control, setControl] = useState(false);
  const [notificationsOpen, setNotificationsOpen] = useState(false);
  const [desktopMenu, setDesktopMenu] = useState(null);
  const entries = useDockEntries(DOCK_ORDER, {
    launcher: { Icon: NovaMark, onOpen: () => setLauncher(true) },
  });
  const displays = screenDisplays();
  const menuItems = [
    { label: 'NOVA Apps', onClick: () => setLauncher(true) },
    { label: 'System Settings', onClick: () => wm.open('settings') },
    '-',
    { label: 'Log Out…', onClick: () => session.quit() },
  ];
  return (
    <ThemeProvider tokens={t}>
      <View key={NOVA_SHELL_BUILD_ID} onContextMenu={(e) => setDesktopMenu({ x: e.x, y: e.y })}
        style={{ width: '100%', height: '100%', background: 'radial-gradient(ellipse at 22% 12%, rgba(92,153,183,.72), transparent 38%), radial-gradient(ellipse at 80% 82%, rgba(91,103,166,.6), transparent 42%), linear-gradient(145deg, #17283a 0%, #253c50 48%, #101d2c 100%)' }}>
        {displays.map((d) => (
          <View key={d.id + ':' + d.x} onContextMenu={(e) => setDesktopMenu({ x: e.x, y: e.y })}
            style={{ position: 'absolute', left: d.x, top: d.y, width: d.w, height: d.h,
              background: 'radial-gradient(ellipse at 22% 12%, rgba(92,153,183,.62), transparent 38%), radial-gradient(ellipse at 80% 82%, rgba(91,103,166,.55), transparent 42%), linear-gradient(145deg, #17283a 0%, #253c50 48%, #101d2c 100%)' }} />
        ))}
        <DesktopWidgets layer="below" />
        {visible.map((w) => <NovaWindow key={w.id} t={t} win={w} focused={w.id === focused} />)}
        <DesktopWidgets layer="above" />
        <Layer name="menubar"><MenuBar t={t} onLauncher={() => setLauncher(true)} onControl={() => {
          setNotificationsOpen(false); setControl((v) => !v);
        }} onNotifications={() => {
          setControl(false); setNotificationsOpen((v) => !v);
        }} notificationsOpen={notificationsOpen} focused={focused} windows={windows} /></Layer>
        <Layer name="dock"><NovaDock t={t} entries={entries} onLauncher={() => setLauncher(true)} /></Layer>
        {control ? <NovaControlCenter t={t} onClose={() => setControl(false)} /> : null}
        {notificationsOpen ? <NovaNotificationCenter t={t} onClose={() => setNotificationsOpen(false)} /> : null}
        {desktopMenu && <GlassMenu t={t} at={desktopMenu} items={menuItems} onClose={() => setDesktopMenu(null)} />}
        {launcher && <Layer name="overlay"><Launcher t={t} appsList={launcherApps} onOpen={launchApp} onClose={() => setLauncher(false)} /></Layer>}
        <Layer name="modal"><PowerDialog /></Layer>
      </View>
    </ThemeProvider>
  );
}
startShell(<Desktop />);

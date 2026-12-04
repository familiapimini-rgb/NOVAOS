// CI smoke-test branch: compile the NOVA-native Control Center entry.
// NOVA Flow Control Center — native controls, not decorative shortcuts.
import {
  View, Text, Slider, ScrollView, screen, wm,
  useSound, defaultSink, sound, useSoundOutputs, SoundOutputList,
  NowPlayingTile, useBacklight, useBluetooth, setBluetoothPower,
  BluetoothGlyph, SignalGlyph, SunGlyph, wifiTile, wifiTileView, admin, t as tr,
} from '@lordos/sdk';
import { useEffect, useState } from 'react';

function Tile({ t, children, style }) {
  return (
    <View style={[{
      padding: 12, borderRadius: 14, backgroundColor: t.panelTile || t.hover,
      border: `1px solid ${t.separator}`, gap: 9,
    }, style]}>
      {children}
    </View>
  );
}

function TileHeading({ t, title, detail, onClick }) {
  return (
    <View onClick={onClick} style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 8 }}>
      <Text style={{ fontSize: 12, fontWeight: 650, color: t.text }}>{title}</Text>
      {detail ? <Text style={{ fontSize: 10, color: t.textDim, maxWidth: 180, textAlign: 'end' }}>{detail}</Text> : null}
    </View>
  );
}

function SoundControl({ t }) {
  const state = useSound();
  const output = defaultSink(state);
  const outputs = useSoundOutputs();
  const [showOutputs, setShowOutputs] = useState(false);
  if (!state.connected || !output) {
    return <Tile t={t}><Text style={{ color: t.textDim, fontSize: 12 }}>{tr('shell.cc.sound')} · {tr('shell.cc.off')}</Text></Tile>;
  }
  const volume = Math.round(Math.max(0, Math.min(1, output.level)) * 100);
  return (
    <Tile t={t}>
      <TileHeading t={t} title={tr('shell.cc.sound')} detail={output.description || output.name} onClick={() => wm.open('settings', { args: { section: 'sound' } })} />
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 9, direction: 'ltr' }}>
        <View onClick={() => sound.setMute('sink', output.index, !output.mute)}
          style={{ width: 26, height: 28, alignItems: 'center', justifyContent: 'center' }}>
          <Text style={{ fontSize: 16, color: t.text }}>{output.mute || volume === 0 ? '◀̸' : volume < 40 ? '◖' : volume < 75 ? '◗' : '◕'}</Text>
        </View>
        <View style={{ flex: 1 }}>
          <Slider value={Math.min(1, output.level)} onChange={(v) => sound.setVolume('sink', output.index, v)} />
        </View>
        <Text style={{ width: 38, textAlign: 'end', color: t.textDim, fontSize: 11 }}>{output.mute ? '—' : `${volume}%`}</Text>
        {outputs.length > 1 ? (
          <View onClick={() => setShowOutputs((v) => !v)} style={{ paddingHorizontal: 7, paddingVertical: 4, borderRadius: 8, backgroundColor: t.control }}>
            <Text style={{ fontSize: 12, color: t.text }}>{showOutputs ? '⌃' : '⌄'}</Text>
          </View>
        ) : null}
      </View>
      {showOutputs && outputs.length > 1 ? <SoundOutputList onPick={() => setShowOutputs(false)} /> : null}
    </Tile>
  );
}

function BrightnessControl({ t }) {
  const backlight = useBacklight();
  if (!backlight) return null;
  const pct = Math.round(backlight.fraction * 100);
  return (
    <Tile t={t}>
      <TileHeading t={t} title={tr('prefs.display.brightness')}
        onClick={() => wm.open('settings', { args: { section: 'displays' } })} />
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 9, direction: 'ltr' }}>
        <SunGlyph color={t.textDim} size={16} />
        <View style={{ flex: 1 }}>
          <Slider value={backlight.fraction} onChange={backlight.set} />
        </View>
        <Text style={{ width: 38, color: t.textDim, fontSize: 11, textAlign: 'end' }}>{pct}%</Text>
      </View>
    </Tile>
  );
}

function BluetoothControl({ t }) {
  const bt = useBluetooth();
  if (!bt?.adapter) return null;
  const connected = (bt.devices || []).find((d) => d.connected);
  const on = !!bt.adapter.powered;
  return (
    <View onClick={() => setBluetoothPower(!on)}
      style={{ flex: 1, minWidth: 0, minHeight: 66, borderRadius: 13, padding: 10,
        backgroundColor: on ? t.accent : t.panelTile || t.hover,
        border: `1px solid ${on ? t.accent : t.separator}`, flexDirection: 'row', alignItems: 'center', gap: 9 }}>
      <View style={{ width: 30, height: 30, borderRadius: 15, backgroundColor: on ? '#fff' : t.control,
        alignItems: 'center', justifyContent: 'center' }}>
        <BluetoothGlyph color={on ? t.accent : t.text} size={15} />
      </View>
      <View style={{ flex: 1, minWidth: 0, gap: 2 }}>
        <Text style={{ fontSize: 12, fontWeight: 600, color: on ? '#fff' : t.text }}>{tr('shell.cc.bluetooth')}</Text>
        <Text style={{ fontSize: 10, color: on ? 'rgba(255,255,255,.82)' : t.textDim }} numberOfLines={1}>
          {on ? (connected?.name || tr('shell.cc.on')) : tr('shell.cc.off')}
        </Text>
      </View>
    </View>
  );
}

function WifiControl({ t, onRefresh }) {
  const [interfaces, setInterfaces] = useState(() => readInterfaces());
  const [pending, setPending] = useState(null);
  const [error, setError] = useState('');
  useEffect(() => {
    const timer = setInterval(() => setInterfaces(readInterfaces()), 5000);
    return () => clearInterval(timer);
  }, []);
  const wifi = wifiTile(interfaces);
  if (!wifi) return null;
  const view = wifiTileView(wifi, pending);
  const toggle = async () => {
    if (!wifi.canSwitch || !admin.available() || pending !== null) {
      wm.open('settings', { args: { section: 'network', page: 'wifi' } });
      return;
    }
    const next = !wifi.on;
    setPending(next);
    setError('');
    try {
      await admin.run(next ? 'net-up' : 'net-down', wifi.name, undefined, { quiet: true });
      const updated = readInterfaces();
      setInterfaces(updated);
      onRefresh?.();
    } catch (e) {
      setError(e?.message || String(e));
    } finally {
      setPending(null);
    }
  };
  const fg = view.on ? '#fff' : t.text;
  const sub = error || view.ssid || tr(view.key || 'shell.cc.connected');
  return (
    <View style={{ flex: 1, minWidth: 0, minHeight: 66, borderRadius: 13, padding: 10,
      backgroundColor: view.on ? t.accent : t.panelTile || t.hover,
      border: `1px solid ${view.on ? t.accent : t.separator}`, flexDirection: 'row', alignItems: 'center', gap: 9 }}>
      <View onClick={toggle} style={{ width: 30, height: 30, borderRadius: 15,
        backgroundColor: view.on ? '#fff' : t.control, alignItems: 'center', justifyContent: 'center' }}>
        <SignalGlyph color={view.on ? t.accent : t.text} size={15} level={view.bars} off={view.dim} />
      </View>
      <View onClick={() => wm.open('settings', { args: { section: 'network', page: 'wifi' } })}
        style={{ flex: 1, minWidth: 0, gap: 2 }}>
        <Text style={{ fontSize: 12, fontWeight: 600, color: fg }}>{tr('shell.cc.wifi')}</Text>
        <Text style={{ fontSize: 10, color: view.on ? 'rgba(255,255,255,.82)' : t.textDim }} numberOfLines={1}>{pending !== null ? tr('shell.cc.on') : sub}</Text>
      </View>
    </View>
  );
}

function readInterfaces() {
  try {
    if (typeof lord !== 'undefined' && lord.net && typeof lord.net.interfaces === 'function') {
      return lord.net.interfaces() || [];
    }
  } catch {}
  return [];
}

export function ControlCenter({ t, onClose }) {
  const close = () => onClose?.();
  return (
    <View onMouseDown={(e) => e.stopPropagation()}
      style={{ position: 'absolute', right: 12, top: 40, width: 352, maxWidth: screen.width - 24,
        maxHeight: screen.height - 54, borderRadius: 20, padding: 13, gap: 10,
        backgroundColor: t.panelBg, backdropFilter: t.blur ? `blur(${t.blur + 10}px)` : undefined,
        border: `1px solid ${t.windowBorder}`, boxShadow: t.shadow }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 2 }}>
        <Text style={{ fontSize: 14, fontWeight: 650, color: t.text }}>{tr('shell.quickSettings') || 'Control Center'}</Text>
        <View onClick={close} style={{ width: 26, height: 26, borderRadius: 13, alignItems: 'center', justifyContent: 'center', backgroundColor: t.control }}>
          <Text style={{ fontSize: 14, color: t.text }}>×</Text>
        </View>
      </View>
      <ScrollView style={{ maxHeight: screen.height - 110 }}>
        <View style={{ gap: 9, paddingBottom: 2 }}>
          <WifiControl t={t} />
          <View style={{ flexDirection: 'row', gap: 9 }}>
            <BluetoothControl t={t} />
            <View style={{ flex: 1, minWidth: 0, minHeight: 66, borderRadius: 13, padding: 10,
              backgroundColor: t.panelTile || t.hover, border: `1px solid ${t.separator}`,
              justifyContent: 'center', gap: 3 }}>
              <Text style={{ fontSize: 11, fontWeight: 600, color: t.text }}>{tr('shell.cc.network')}</Text>
              <Text onClick={() => { close(); wm.open('settings', { args: { section: 'network' } }); }}
                style={{ fontSize: 10, color: t.textDim }}>{tr('shell.cc.openSettings') || 'Network settings'} ›</Text>
            </View>
          </View>
          <SoundControl t={t} />
          <BrightnessControl t={t} />
          <NowPlayingTile />
          <View style={{ flexDirection: 'row', gap: 9 }}>
            <View onClick={() => { close(); wm.open('settings', { args: { section: 'sound' } }); }}
              style={{ flex: 1, padding: 11, borderRadius: 12, backgroundColor: t.panelTile || t.hover,
                border: `1px solid ${t.separator}`, alignItems: 'center' }}>
              <Text style={{ fontSize: 11, fontWeight: 600, color: t.text }}>{tr('prefs.sound.title') || 'Audio settings'}</Text>
            </View>
            <View onClick={() => { close(); wm.open('settings', { args: { section: 'displays' } }); }}
              style={{ flex: 1, padding: 11, borderRadius: 12, backgroundColor: t.panelTile || t.hover,
                border: `1px solid ${t.separator}`, alignItems: 'center' }}>
              <Text style={{ fontSize: 11, fontWeight: 600, color: t.text }}>{tr('prefs.display.title') || 'Display settings'}</Text>
            </View>
          </View>
        </View>
      </ScrollView>
    </View>
  );
}

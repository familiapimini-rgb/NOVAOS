// NOVA Flow Notification Center: native session history and Do Not Disturb controls.
import {
  View, Text, ScrollView, Toggle, screen, useStore, notifyHistory, clearNotifyHistory,
  settings, notifyPrefs, dndActive, getApp, appName, formatTime, openNotification, t as tr,
} from '@lordos/sdk';

function NotificationCard({ t, item, onClose, onRemove }) {
  const AppIcon = getApp(item.app)?.Icon || item.Icon;
  return (
    <View style={{ padding: 11, borderRadius: 12, gap: 6,
      backgroundColor: t.panelTile || t.hover, border: `1px solid ${t.separator}` }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
        {AppIcon ? <AppIcon size={27} /> : (
          <View style={{ width: 27, height: 27, borderRadius: 8,
            backgroundColor: t.control, alignItems: 'center', justifyContent: 'center' }}>
            <Text style={{ color: t.accent, fontSize: 13 }}>•</Text>
          </View>
        )}
        <View style={{ flex: 1, minWidth: 0, gap: 2 }}>
          <Text style={{ color: t.textDim, fontSize: 10 }}>{getApp(item.app) ? appName(getApp(item.app)) : item.label || item.app || 'NOVAOS'}</Text>
          <Text style={{ color: t.textDim, fontSize: 10 }}>{formatTime(new Date(item.time))}</Text>
        </View>
        <View onClick={(e) => { e.stopPropagation(); onRemove(item.id); }}
          style={{ width: 24, height: 24, alignItems: 'center', justifyContent: 'center', borderRadius: 12, backgroundColor: t.control }}>
          <Text style={{ color: t.textDim, fontSize: 13 }}>×</Text>
        </View>
      </View>
      <View onClick={() => { if (openNotification(item)) onClose(); }}>
        <Text style={{ fontSize: 12, fontWeight: 650, color: t.text }}>{item.title}</Text>
        {item.body ? <Text style={{ fontSize: 11, color: t.textDim, lineHeight: 1.35, numberOfLines: 3 }}>{item.body}</Text> : null}
      </View>
      {item.actions?.length ? (
        <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: 6 }}>
          {item.actions.map((action, i) => (
            <View key={action.id || i} onClick={(e) => {
              e.stopPropagation();
              if (openNotification(item, action)) onClose();
            }} style={{ paddingHorizontal: 10, height: 25, borderRadius: 8, justifyContent: 'center',
              backgroundColor: action.primary ? t.accent : t.control }}>
              <Text style={{ fontSize: 10, fontWeight: 600, color: action.primary ? '#fff' : t.text }}>{action.label}</Text>
            </View>
          ))}
        </View>
      ) : null}
      {item.progress != null ? (
        <View style={{ height: 4, borderRadius: 2, overflow: 'hidden', backgroundColor: t.separator }}>
          <View style={{ width: `${Math.round(item.progress * 100)}%`, height: 4, backgroundColor: t.accent }} />
        </View>
      ) : null}
    </View>
  );
}

export function NotificationCenter({ t, onClose }) {
  const items = useStore(notifyHistory);
  const dnd = dndActive();
  const groups = [];
  const seen = new Set();
  for (const item of items) {
    const key = item.app || item.label || 'system';
    if (seen.has(key)) continue;
    seen.add(key);
    groups.push({ key, items: items.filter((x) => (x.app || x.label || 'system') === key).slice(0, 6) });
  }
  const remove = (id) => notifyHistory.set((list) => list.filter((n) => n.id !== id));
  const toggleDnd = (on) => settings.set((s) => ({ ...s, notifications: { ...notifyPrefs(s), dnd: !!on } }));

  return (
    <View onMouseDown={(e) => e.stopPropagation()}
      style={{ position: 'absolute', right: 12, top: 40, width: Math.min(352, screen.width - 24), maxWidth: screen.width - 24,
        maxHeight: screen.height - 54, borderRadius: 20, padding: 13, gap: 10,
        backgroundColor: t.panelBg, backdropFilter: t.blur ? `blur(${t.blur + 10}px)` : undefined,
        border: `1px solid ${t.windowBorder}`, boxShadow: t.shadow }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
        <View style={{ flex: 1, gap: 2 }}>
          <Text style={{ fontSize: 14, fontWeight: 650, color: t.text }}>Notifications</Text>
          <Text style={{ fontSize: 10, color: t.textDim }}>{items.length} · {dnd ? 'Do Not Disturb' : 'Alerts enabled'}</Text>
        </View>
        <Text style={{ fontSize: 10, color: t.textDim }}>Do Not Disturb</Text>
        <Toggle small on={dnd} onChange={toggleDnd} />
        {items.length ? (
          <View onClick={clearNotifyHistory} style={{ paddingHorizontal: 9, height: 25, borderRadius: 8,
            backgroundColor: t.control, justifyContent: 'center' }}>
            <Text style={{ color: t.text, fontSize: 10 }}>Clear all</Text>
          </View>
        ) : null}
        <View onClick={onClose} style={{ width: 25, height: 25, borderRadius: 13, backgroundColor: t.control,
          justifyContent: 'center', alignItems: 'center' }}>
          <Text style={{ color: t.text, fontSize: 14 }}>×</Text>
        </View>
      </View>
      <ScrollView style={{ maxHeight: 560 }}>
        <View style={{ gap: 10, paddingBottom: 2 }}>
          {groups.length ? groups.map((group) => {
            const AppIcon = getApp(group.key)?.Icon;
            return (
              <View key={group.key} style={{ gap: 6 }}>
                <View style={{ flexDirection: 'row', alignItems: 'center', gap: 7, paddingHorizontal: 3 }}>
                  {AppIcon ? <AppIcon size={15} /> : null}
                  <Text style={{ color: t.textDim, fontSize: 10, fontWeight: 650 }}>
                    {getApp(group.key) ? appName(getApp(group.key)) : group.items[0].label || group.key}
                  </Text>
                </View>
                {group.items.map((item) => (
                  <NotificationCard key={item.id} t={t} item={item} onClose={onClose} onRemove={remove} />
                ))}
              </View>
            );
          }) : (
            <View style={{ minHeight: 132, alignItems: 'center', justifyContent: 'center', gap: 5 }}>
              <Text style={{ color: t.textDim, fontSize: 27 }}>◌</Text>
              <Text style={{ color: t.text, fontSize: 12 }}>No notifications</Text>
              <Text style={{ color: t.textDim, fontSize: 10 }}>You're all caught up.</Text>
            </View>
          )}
        </View>
      </ScrollView>
    </View>
  );
}

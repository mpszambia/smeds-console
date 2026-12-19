import { Anchor, Group, Loader, Text } from '@mantine/core';
import { IconExternalLink } from '@tabler/icons-react';
import { useState } from 'react';
import type { MenuApplication } from '@/api/menu';
import { LegacyEmbed } from '@/components/LegacyEmbed';

/** Legacy bridge: an application not yet ported opens its DHTMLX page inside the new work area. */
export function LegacyFrame({ app }: { app: MenuApplication }) {
  const [busy, setBusy] = useState(true);
  if (!app.legacyUrl) {
    return <Text p="lg" c="dimmed">This application has no page yet.</Text>;
  }
  return (
    <div style={{ display: 'flex', flexDirection: 'column', flex: 1, minHeight: 0 }}>
      <Group justify="space-between" px="md" py={6} style={{ flex: '0 0 auto', borderBottom: '1px solid #E3E7EA', background: '#FFFFFF' }}>
        <Group gap={8}>
          <Text fz={13} fw={600}>{app.name}</Text>
          {busy && <Loader size={12} color="smedsRed" aria-label="Loading" />}
        </Group>
        <Group gap={6}>
          <Text fz={12} c="dimmed">Legacy page, not yet ported</Text>
          <Anchor href={app.legacyUrl} target="_blank" fz={12} aria-label={`Open ${app.name} on its own`}>
            <IconExternalLink size={14} />
          </Anchor>
        </Group>
      </Group>
      <LegacyEmbed url={app.legacyUrl} title={`${app.name} (legacy page)`} onBusy={setBusy} />
    </div>
  );
}

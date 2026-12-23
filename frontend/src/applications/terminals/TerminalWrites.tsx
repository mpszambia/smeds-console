import { Alert, Box, Button, Group, Modal, Paper, Radio, Select, SimpleGrid, Stack, Switch, Text, TextInput } from '@mantine/core';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { api } from '@/api/client';
import { useChoices } from '@/components/FormDialog';
import { useBase, useGet } from '../common';

/** Terminal administration (R7a): register, move, activate, settings. Administrators only (the API checks). */

interface Choice { id: number; name: string }

function ErrorLine({ error }: { error: unknown }) {
  return error ? <Alert color="red" variant="light" p="xs"><Text fz={13}>{(error as Error).message}</Text></Alert> : null;
}

function LocationPicker({ org, loc, setOrg, setLoc }: { org: string | null; loc: string | null; setOrg: (v: string | null) => void; setLoc: (v: string | null) => void }) {
  const choices = useChoices();
  const locations = useGet<Choice[]>(org ? `/terminals/locations?organizationId=${org}` : undefined);
  return (
    <>
      <Select label="Organisation" required searchable data={choices.data?.organizations ?? []} value={org} onChange={(v) => { setOrg(v); setLoc(null); }} />
      <Select label="Location" required searchable disabled={!org} value={loc} onChange={setLoc}
              data={(locations.data ?? []).map((l) => ({ value: String(l.id), label: l.name }))} nothingFoundMessage="This organisation has no locations" />
    </>
  );
}

export function RegisterTerminalButton() {
  const [opened, setOpened] = useState(false);
  const [imei, setImei] = useState('');
  const [org, setOrg] = useState<string | null>(null); const [loc, setLoc] = useState<string | null>(null);
  const navigate = useNavigate();
  const base = useBase();
  const qc = useQueryClient();
  const save = useMutation({
    mutationFn: () => api.post<{ id: number }>('/terminals', { imei, locationId: Number(loc) }),
    onSuccess: (r) => { qc.invalidateQueries(); setOpened(false); if (r.id > 0) navigate(`${base}/${r.id}`); },
  });
  return (
    <>
      <Button size="compact-sm" color="navy.8" onClick={() => { save.reset(); setOpened(true); }}>Register terminal</Button>
      <Modal opened={opened} onClose={() => setOpened(false)} title="Register a POS terminal">
        <form onSubmit={(e) => { e.preventDefault(); if (imei.trim() && loc) save.mutate(); }}>
          <Stack gap="sm">
            <TextInput label="IMEI" required description="15 digits: dial *#06# on the device" value={imei} onChange={(e) => setImei(e.currentTarget.value)} />
            <LocationPicker org={org} loc={loc} setOrg={setOrg} setLoc={setLoc} />
            <ErrorLine error={save.error} />
            <Group justify="flex-end">
              <Button variant="default" onClick={() => setOpened(false)}>Cancel</Button>
              <Button type="submit" color="navy.8" loading={save.isPending} disabled={!imei.trim() || !loc}>Register</Button>
            </Group>
          </Stack>
        </form>
      </Modal>
    </>
  );
}

export function TerminalActions({ id, active, organizationId, locationId }: { id: number; active: boolean; organizationId?: number; locationId?: number }) {
  const [opened, setOpened] = useState(false);
  const [org, setOrg] = useState<string | null>(null); const [loc, setLoc] = useState<string | null>(null);
  const qc = useQueryClient();
  const save = useMutation({
    mutationFn: (v: Record<string, unknown>) => api.put(`/terminals/${id}`, v),
    onSuccess: () => { qc.invalidateQueries(); setOpened(false); },
  });
  return (
    <Group gap={6}>
      {!opened && save.isError && <Text fz={12} c="red.8" maw={300}>{(save.error as Error).message}</Text>}
      <Button size="compact-sm" variant="default" onClick={() => {
        save.reset(); setOrg(organizationId ? String(organizationId) : null); setLoc(locationId ? String(locationId) : null); setOpened(true);
      }}>Move</Button>
      <Button size="compact-sm" variant={active ? 'default' : 'filled'} color={active ? 'red' : 'navy.8'} loading={save.isPending && !opened}
              onClick={() => { if (window.confirm(active ? 'Deactivate this terminal?' : 'Activate this terminal?')) save.mutate({ active: !active }); }}>
        {active ? 'Deactivate' : 'Activate'}
      </Button>
      <Modal opened={opened} onClose={() => setOpened(false)} title="Move terminal">
        <Stack gap="sm">
          <LocationPicker org={org} loc={loc} setOrg={setOrg} setLoc={setLoc} />
          <ErrorLine error={save.error} />
          <Group justify="flex-end">
            <Button variant="default" onClick={() => setOpened(false)}>Cancel</Button>
            <Button color="navy.8" loading={save.isPending} disabled={!loc || loc === String(locationId)} onClick={() => save.mutate({ locationId: Number(loc) })}>Save</Button>
          </Group>
        </Stack>
      </Modal>
    </Group>
  );
}

interface Option { settingId: number; subConfigId: number; tertiaryId: number; name?: string; description?: string; code?: string; on: boolean; exclusive?: boolean; children: Option[] }
interface Group_ { type: string; settings: Option[] }

const countRows = (options: Option[]): number => options.reduce((n, o) => n + 1 + countRows(o.children), 0);

/** Settings by type; sub-settings indented under their setting. */
export function SettingsEditor({ id }: { id: number }) {
  const q = useGet<Group_[]>(`/terminals/${id}/setting-options`);
  const qc = useQueryClient();
  const toggle = useMutation({
    mutationFn: (o: Option & { want: boolean }) => api.put(`/terminals/${id}/settings`, { settingId: o.settingId, subConfigId: o.subConfigId, tertiaryId: o.tertiaryId, on: o.want }),
    onSuccess: () => qc.invalidateQueries(),
  });
  const row = (o: Option, depth: number) => (
    <Box key={`${o.settingId}:${o.subConfigId}:${o.tertiaryId}`} pl={depth * 22}>
      {o.exclusive
        ? <Radio size="sm" my={4} checked={o.on} disabled={toggle.isPending} label={o.name ?? o.code ?? '–'} description={o.description || undefined}
                 onChange={() => { if (!o.on) toggle.mutate({ ...o, want: true }); }} />
        : <Switch size="sm" my={4} checked={o.on} disabled={toggle.isPending} label={o.name ?? o.code ?? '–'} description={o.description || undefined}
                  onChange={(e) => toggle.mutate({ ...o, want: e.currentTarget.checked })} />}
      {o.children.map((c) => row(c, depth + 1))}
    </Box>
  );
  if (q.isError) return <ErrorLine error={q.error} />;
  return (
    <Stack gap="sm" mt="xs" style={{ flex: 1, minHeight: 0, overflowY: 'auto' }}>
      <ErrorLine error={toggle.error} />
      <SimpleGrid cols={{ base: 1, sm: 2, lg: 3, xl: 4 }} spacing="sm" verticalSpacing="sm">
        {(q.data ?? []).map((g) => {
          // Large groups (e.g. Location Services, with sub-options) span the full width and lay their
          // settings out side by side, so the page reads across instead of scrolling down.
          const wide = countRows(g.settings) > 8;
          return (
            <Paper key={g.type} withBorder p="sm" radius="sm" style={wide ? { gridColumn: '1 / -1' } : undefined}>
              <Text fw={600} fz={14} mb={4}>{g.type}</Text>
              {wide
                ? <SimpleGrid cols={{ base: 1, sm: 2, lg: 3, xl: 4 }} spacing="lg" verticalSpacing="xs">
                    {g.settings.map((s) => <div key={s.settingId}>{row(s, 0)}</div>)}
                  </SimpleGrid>
                : g.settings.map((s) => row(s, 0))}
            </Paper>
          );
        })}
      </SimpleGrid>
      {q.isLoading && <Text c="dimmed" fz={13}>Loading…</Text>}
      {!q.isLoading && (q.data ?? []).length === 0 && <Text c="dimmed" fz={13}>No terminal settings are defined.</Text>}
    </Stack>
  );
}

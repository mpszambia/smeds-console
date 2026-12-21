import { Alert, Anchor, Badge, Button, Group, Modal, Paper, Select, SimpleGrid, Stack, Text, TextInput } from '@mantine/core';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { api } from '@/api/client';
import { useChoices } from '@/components/FormDialog';
import { useBase, useGet } from '../common';

/** User administration (R7a): create, edit, enable/disable, role, placement; application access is read-only (set on the role). Administrators only (the API checks). */

interface Choice { id: number; name: string }
interface Choices { roles: Choice[]; locations?: Choice[] }

const asOptions = (l?: Choice[]) => (l ?? []).map((c) => ({ value: String(c.id), label: c.name }));

function useUserChoices(organizationId?: string | null) {
  return useGet<Choices>(`/users/choices${organizationId ? `?organizationId=${organizationId}` : ''}`);
}

function ErrorLine({ error }: { error: unknown }) {
  return error ? <Alert color="red" variant="light" p="xs"><Text fz={13}>{(error as Error).message}</Text></Alert> : null;
}

/** Organisation, then one of its locations. */
function Placement({ org, loc, setOrg, setLoc }: { org: string | null; loc: string | null; setOrg: (v: string | null) => void; setLoc: (v: string | null) => void }) {
  const choices = useChoices();
  const c = useUserChoices(org);
  return (
    <>
      <Select label="Organisation" required searchable data={choices.data?.organizations ?? []} value={org}
              onChange={(v) => { setOrg(v); setLoc(null); }} />
      <Select label="Location" required searchable disabled={!org} data={asOptions(c.data?.locations)} value={loc} onChange={setLoc}
              nothingFoundMessage="This organisation has no locations" />
    </>
  );
}

export function NewUserButton() {
  const [opened, setOpened] = useState(false);
  const [first, setFirst] = useState(''); const [last, setLast] = useState('');
  const [phone, setPhone] = useState(''); const [email, setEmail] = useState('');
  const [org, setOrg] = useState<string | null>(null); const [loc, setLoc] = useState<string | null>(null);
  const [role, setRole] = useState<string | null>(null);
  const [preview, setPreview] = useState('');
  const c = useUserChoices();
  const navigate = useNavigate();
  const base = useBase();
  const qc = useQueryClient();
  useEffect(() => {
    if (!first.trim() || !last.trim()) { setPreview(''); return; }
    const t = setTimeout(() => {
      api.get<{ userName: string }>(`/users/username-preview?first=${encodeURIComponent(first.trim())}&last=${encodeURIComponent(last.trim())}`)
        .then((r) => setPreview(r.userName)).catch(() => setPreview(''));
    }, 400);
    return () => clearTimeout(t);
  }, [first, last]);
  useEffect(() => {
    if (opened && !role && c.data) setRole(String(c.data.roles.find((r) => /clerk/i.test(r.name))?.id ?? '') || null);
  }, [opened, c.data, role]);
  const save = useMutation({
    mutationFn: () => api.post<{ id: number; userName: string }>('/users', {
      firstName: first, lastName: last, phoneNumber: phone, email, organizationId: Number(org), locationId: Number(loc), roleId: role ? Number(role) : undefined,
    }),
    onSuccess: (r) => { qc.invalidateQueries(); setOpened(false); navigate(`${base}/${r.id}`); },
  });
  const ready = first.trim() && last.trim() && phone.trim() && org && loc;
  return (
    <>
      <Button size="compact-sm" color="navy.8" onClick={() => { save.reset(); setOpened(true); }}>New user</Button>
      <Modal opened={opened} onClose={() => setOpened(false)} title="New user" size="lg">
        <form onSubmit={(e) => { e.preventDefault(); if (ready) save.mutate(); }}>
          <Stack gap="sm">
            <SimpleGrid cols={2}>
              <TextInput label="First name" required value={first} onChange={(e) => setFirst(e.currentTarget.value)} />
              <TextInput label="Last name" required value={last} onChange={(e) => setLast(e.currentTarget.value)} />
            </SimpleGrid>
            <Text fz={12} c="dimmed">User name: <b>{preview || '…'}</b> (set by the platform from the names)</Text>
            <SimpleGrid cols={2}>
              <TextInput label="Mobile number" required description="The sign-in code is sent here" placeholder="0971234567" value={phone}
                         onChange={(e) => setPhone(e.currentTarget.value)} />
              <TextInput label="Email" value={email} onChange={(e) => setEmail(e.currentTarget.value)} />
            </SimpleGrid>
            <SimpleGrid cols={2}><Placement org={org} loc={loc} setOrg={setOrg} setLoc={setLoc} /></SimpleGrid>
            <Select label="Role" data={asOptions(c.data?.roles)} value={role} onChange={setRole} searchable />
            <ErrorLine error={save.error} />
            <Group justify="flex-end">
              <Button variant="default" onClick={() => setOpened(false)}>Cancel</Button>
              <Button type="submit" color="navy.8" loading={save.isPending} disabled={!ready}>Create user</Button>
            </Group>
          </Stack>
        </form>
      </Modal>
    </>
  );
}

export interface EditableUser {
  id: number; firstName?: string; lastName?: string; phone?: string; email?: string; roleId?: number; organizationId?: number; locationId?: number; enabled: boolean;
}

/** The record's action buttons: details, role, placement, enable/disable. */
export function UserActions({ u }: { u: EditableUser }) {
  const [open, setOpen] = useState<'details' | 'role' | 'placement' | null>(null);
  const qc = useQueryClient();
  const c = useUserChoices();
  const [first, setFirst] = useState(''); const [last, setLast] = useState(''); const [phone, setPhone] = useState(''); const [email, setEmail] = useState('');
  const [role, setRole] = useState<string | null>(null);
  const [org, setOrg] = useState<string | null>(null); const [loc, setLoc] = useState<string | null>(null);
  const done = () => { qc.invalidateQueries(); setOpen(null); };
  const save = useMutation({
    mutationFn: (what: 'details' | 'role' | 'placement' | 'enabled') => {
      if (what === 'details') return api.put(`/users/${u.id}`, { firstName: first, lastName: last, phoneNumber: phone, email });
      if (what === 'role') return api.put(`/users/${u.id}/role`, { roleId: Number(role) });
      if (what === 'placement') return api.put(`/users/${u.id}/placement`, { organizationId: Number(org), locationId: Number(loc) });
      return api.put(`/users/${u.id}/enabled`, { enabled: !u.enabled });
    },
    onSuccess: done,
  });
  const openDialog = (what: 'details' | 'role' | 'placement') => {
    save.reset();
    setFirst(u.firstName ?? ''); setLast(u.lastName ?? ''); setPhone(u.phone ?? ''); setEmail(u.email ?? '');
    setRole(u.roleId ? String(u.roleId) : null);
    setOrg(u.organizationId ? String(u.organizationId) : null); setLoc(u.locationId ? String(u.locationId) : null);
    setOpen(what);
  };
  const footer = (what: 'details' | 'role' | 'placement', ok: boolean) => (
    <>
      <ErrorLine error={save.error} />
      <Group justify="flex-end">
        <Button variant="default" onClick={() => setOpen(null)}>Cancel</Button>
        <Button color="navy.8" loading={save.isPending} disabled={!ok} onClick={() => save.mutate(what)}>Save</Button>
      </Group>
    </>
  );
  return (
    <Group gap={6}>
      {open === null && save.isError && <Text fz={12} c="red.8" maw={300}>{(save.error as Error).message}</Text>}
      <Button size="compact-sm" variant="default" onClick={() => openDialog('details')}>Edit</Button>
      <Button size="compact-sm" variant="default" onClick={() => openDialog('role')}>Role</Button>
      <Button size="compact-sm" variant="default" onClick={() => openDialog('placement')}>Move</Button>
      <Button size="compact-sm" variant={u.enabled ? 'default' : 'filled'} color={u.enabled ? 'red' : 'navy.8'} loading={save.isPending && open === null}
              onClick={() => { if (window.confirm(u.enabled ? 'Disable this account? The user can no longer sign in.' : 'Enable this account?')) save.mutate('enabled'); }}>
        {u.enabled ? 'Disable' : 'Enable'}
      </Button>
      <Modal opened={open === 'details'} onClose={() => setOpen(null)} title="Edit user">
        <Stack gap="sm">
          <SimpleGrid cols={2}>
            <TextInput label="First name" required value={first} onChange={(e) => setFirst(e.currentTarget.value)} />
            <TextInput label="Last name" required value={last} onChange={(e) => setLast(e.currentTarget.value)} />
          </SimpleGrid>
          <TextInput label="Mobile number" required description="The sign-in code is sent here" value={phone} onChange={(e) => setPhone(e.currentTarget.value)} />
          <TextInput label="Email" value={email} onChange={(e) => setEmail(e.currentTarget.value)} />
          {footer('details', !!(first.trim() && last.trim() && phone.trim()))}
        </Stack>
      </Modal>
      <Modal opened={open === 'role'} onClose={() => setOpen(null)} title="Change role">
        <Stack gap="sm">
          <Select label="Role" data={asOptions(c.data?.roles)} value={role} onChange={setRole} searchable />
          {footer('role', !!role && role !== String(u.roleId))}
        </Stack>
      </Modal>
      <Modal opened={open === 'placement'} onClose={() => setOpen(null)} title="Move to another organisation or location">
        <Stack gap="sm">
          <Placement org={org} loc={loc} setOrg={setOrg} setLoc={setLoc} />
          {footer('placement', !!(org && loc) && (org !== String(u.organizationId) || loc !== String(u.locationId)))}
        </Stack>
      </Modal>
    </Group>
  );
}

interface AccessApp { id: number; code: string; name: string; description?: string; active: boolean; granted: boolean }
interface AccessModule { id: number; code: string; name: string; active: boolean; applications: AccessApp[] }
interface EffectiveAccess { roleId?: number; roleName?: string; source: 'ROLE' | 'INDIVIDUAL'; modules: AccessModule[] }

/** What the user can open, read-only. Access is set on the role; until the role is configured the older individual permissions apply. */
export function EffectiveAccess({ id }: { id: number }) {
  const base = useBase();
  const q = useGet<EffectiveAccess>(`/users/${id}/access`);
  if (q.isError) return <ErrorLine error={q.error} />;
  const d = q.data;
  const modules = (d?.modules ?? []).filter((m) => m.applications.some((a) => a.granted));
  const role = d?.roleId ? <Anchor component={Link} to={`${base}/roles/${d.roleId}/applications`}>{d.roleName ?? `role ${d.roleId}`}</Anchor> : 'no role';
  return (
    <Stack gap="sm" mt="xs" style={{ flex: 1, minHeight: 0, overflowY: 'auto' }}>
      {d && (d.source === 'ROLE'
        ? <Text fz={13} c="dimmed">From the role {role}. To change what this user can open, change the role or give the user another role.</Text>
        : <Alert color="orange" variant="light" p="xs"><Text fz={13}>The role {role} is not configured yet, so these are the user&apos;s older individual
            permissions. They stop applying once applications are ticked on the role.</Text></Alert>)}
      {modules.map((m) => (
        <Paper key={m.id} withBorder p="sm" radius="sm">
          <Group gap={8} mb={6}>
            <Text fw={600} fz={14}>{m.name}</Text>
            <Badge size="xs" variant="light" color="gray">{m.code}</Badge>
            <Text fz={12} c="dimmed" ml="auto">{m.applications.filter((a) => a.granted).length} of {m.applications.length}</Text>
          </Group>
          <Group gap={6}>
            {m.applications.filter((a) => a.granted).map((a) => <Badge key={a.id} variant="light" color="navy" radius="sm" tt="none" fw={500}>{a.name}</Badge>)}
          </Group>
        </Paper>
      ))}
      {d && modules.length === 0 && <Text c="dimmed" fz={13}>This user cannot open any application.</Text>}
      {q.isLoading && <Text c="dimmed" fz={13}>Loading…</Text>}
    </Stack>
  );
}

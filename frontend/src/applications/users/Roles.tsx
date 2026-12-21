import { Alert, Anchor, Badge, Button, Checkbox, Group, Modal, Paper, SegmentedControl, Select, SimpleGrid, Stack, Switch, Text, TextInput, Textarea } from '@mantine/core';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo, useState } from 'react';
import { Link, Route, Routes, useNavigate, useParams } from 'react-router-dom';
import { api } from '@/api/client';
import { DataTable } from '@/components/DataTable';
import { Page, PageHeader } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { humanize } from '@/lib/format';
import { fmtCount, subText, useBase, useGet } from '../common';
import { UsersViews } from './UsersViews';

/**
 * Roles (R7b). Access is held by the role: its users open exactly the applications ticked here, sign in where the role
 * allows, at the role's level and scope. Each user holds one role. A role with nothing ticked is "not configured" and
 * its users keep their older individual permissions until it is.
 */

export interface Role {
  id: number; name: string; description?: string; roleType: string; scope: string; consoleAccess: boolean; posAccess: boolean;
  level: string; active: boolean; users: number; enabledUsers: number; applications: number; configured: boolean;
}
export interface AccessApp { id: number; code: string; name: string; description?: string; active: boolean; granted: boolean }
export interface AccessModule { id: number; code: string; name: string; active: boolean; applications: AccessApp[] }

const TYPES = [
  { value: 'ADMIN', label: 'Administrator' }, { value: 'PRINCIPAL', label: 'Principal' },
  { value: 'MANAGER', label: 'Manager' }, { value: 'CLERK', label: 'Clerk' },
];
const SCOPES = [
  { value: 'ALL', label: 'All organisations' }, { value: 'ORGANIZATION', label: 'Own organisation' },
  { value: 'DEPARTMENT', label: 'Own department' }, { value: 'UNIT', label: 'Own location' },
];
const LEVELS = [{ value: 'VIEW', label: 'View' }, { value: 'OPERATE', label: 'Operate' }, { value: 'APPROVE', label: 'Approve' }];
const label = (list: { value: string; label: string }[], v?: string) =>
  list.find((x) => x.value === v)?.label ?? (!v || v === 'NONE' || v === 'UNKNOWN' ? 'Not set' : humanize(v));
/** Leaves out a scope that is not one of the four (older roles hold NONE), so saving other changes does not touch it. */
const withScope = (f: RoleForm) => (SCOPES.some((x) => x.value === f.scope) ? { ...f } : { ...f, scope: undefined });
const channels = (r: Role) => [r.consoleAccess && 'Console', r.posAccess && 'POS'].filter(Boolean).join(' · ') || 'None';

function ErrorLine({ error }: { error: unknown }) {
  return error ? <Alert color="red" variant="light" p="xs"><Text fz={13}>{(error as Error).message}</Text></Alert> : null;
}

export function RolesApp() {
  return (
    <Routes>
      <Route index element={<RoleList />} />
      <Route path=":id/*" element={<RoleRecord />} />
    </Routes>
  );
}

const col = createColumnHelper<Role>();

function RoleList() {
  const base = useBase();
  const q = useGet<Role[]>('/roles');
  const columns = useMemo(() => [
    col.accessor('name', {
      header: 'Role', meta: { width: '30%' },
      cell: (c) => <div style={{ minWidth: 0 }}><Anchor component={Link} to={`${base}/roles/${c.row.original.id}`} c="dark.8" fw={600} underline="hover">{c.getValue()}</Anchor>
        <div style={{ ...subText, whiteSpace: 'normal' }}>{c.row.original.description || ''}</div></div>,
    }),
    col.accessor((r) => label(TYPES, r.roleType), { id: 'type', header: 'Type', meta: { width: '13%' } }),
    col.accessor((r) => channels(r), { id: 'channels', header: 'Signs in to', meta: { width: '13%' } }),
    col.accessor('level', {
      header: 'Level · scope', meta: { width: '17%' },
      cell: (c) => <div style={{ minWidth: 0 }}>{label(LEVELS, c.row.original.level)}<div style={subText}>{label(SCOPES, c.row.original.scope)}</div></div>,
    }),
    col.accessor('applications', {
      header: 'Applications', meta: { width: '15%', nowrap: true },
      cell: (c) => c.row.original.configured ? fmtCount(c.getValue()) : <Text span fz={13} c="orange.8">Not configured</Text>,
    }),
    col.accessor('users', { header: 'Users', meta: { width: '10%', numeric: true }, cell: (c) => fmtCount(c.getValue()) }),
  ], [base]);
  return (
    <Page>
      <PageHeader title="Roles" description="What each role's users can open, where they sign in, and at what level" beside={<UsersViews />} actions={<NewRoleButton />} />
      {q.isError && <ErrorLine error={q.error} />}
      <DataTable label="Roles" data={q.data ?? []} columns={columns} getRowId={(r) => String(r.id)} loading={q.isLoading} isActive={(r) => r.active}
                 footer={`${q.data?.length ?? 0} roles. A role that is not configured leaves its users on their older individual permissions.`} />
    </Page>
  );
}

interface RoleForm { name: string; description: string; roleType: string; scope: string; level: string; consoleAccess: boolean; posAccess: boolean }

function RoleFields({ f, set }: { f: RoleForm; set: (f: RoleForm) => void }) {
  return (
    <>
      <TextInput label="Name" required value={f.name} onChange={(e) => set({ ...f, name: e.currentTarget.value })} />
      <Textarea label="Description" autosize minRows={2} value={f.description} onChange={(e) => set({ ...f, description: e.currentTarget.value })} />
      <SimpleGrid cols={2}>
        <Select label="Type" data={TYPES} value={f.roleType} allowDeselect={false} onChange={(v) => v && set({ ...f, roleType: v })}
                description="Administrator manages users and roles" />
        <Select label="Scope" data={SCOPES} value={SCOPES.some((x) => x.value === f.scope) ? f.scope : null} placeholder="Not set"
                allowDeselect={false} onChange={(v) => v && set({ ...f, scope: v })} description="Whose records the users see" />
      </SimpleGrid>
      <Stack gap={4}>
        <Text fz={14} fw={500}>Level</Text>
        <SegmentedControl data={LEVELS} value={f.level} onChange={(v) => set({ ...f, level: v })} />
        <Text fz={12} c="dimmed">View: read only. Operate: day-to-day work. Approve: also approves and authorises.</Text>
      </Stack>
      <Stack gap={6}>
        <Text fz={14} fw={500}>Signs in to</Text>
        <Switch label="Console (web)" checked={f.consoleAccess} onChange={(e) => set({ ...f, consoleAccess: e.currentTarget.checked })} />
        <Switch label="POS terminals" checked={f.posAccess} onChange={(e) => set({ ...f, posAccess: e.currentTarget.checked })} />
      </Stack>
      <Text fz={12} c="dimmed">Sign-in channels, level and scope are recorded now and enforced from the Security stage.</Text>
    </>
  );
}

const blank: RoleForm = { name: '', description: '', roleType: 'CLERK', scope: 'ORGANIZATION', level: 'OPERATE', consoleAccess: true, posAccess: false };

function NewRoleButton() {
  const base = useBase();
  const navigate = useNavigate();
  const [opened, setOpened] = useState(false);
  const [f, setF] = useState<RoleForm>(blank);
  const qc = useQueryClient();
  const create = useMutation({
    mutationFn: (v: RoleForm) => api.post<Role>('/roles', v),
    onSuccess: (r: Role) => { qc.invalidateQueries(); setOpened(false); navigate(`${base}/roles/${r.id}/applications`); },
  });
  return (
    <>
      <Button color="navy.8" onClick={() => { create.reset(); setF(blank); setOpened(true); }}>New role</Button>
      <Modal opened={opened} onClose={() => setOpened(false)} title="New role">
        <Stack gap="sm">
          <RoleFields f={f} set={setF} />
          <ErrorLine error={create.error} />
          <Group justify="flex-end">
            <Button variant="default" onClick={() => setOpened(false)}>Cancel</Button>
            <Button color="navy.8" loading={create.isPending} disabled={!f.name.trim()} onClick={() => create.mutate(f)}>Create and choose applications</Button>
          </Group>
        </Stack>
      </Modal>
    </>
  );
}

function RoleActions({ r }: { r: Role }) {
  const [opened, setOpened] = useState(false);
  const [f, setF] = useState<RoleForm>(blank);
  const qc = useQueryClient();
  const save = useMutation({
    mutationFn: (v: Record<string, unknown>) => api.put(`/roles/${r.id}`, v),
    onSuccess: () => { qc.invalidateQueries(); setOpened(false); },
  });
  return (
    <Group gap={6}>
      {!opened && save.isError && <Text fz={12} c="red.8" maw={320}>{(save.error as Error).message}</Text>}
      <Button size="compact-sm" variant="default" onClick={() => {
        save.reset();
        setF({ name: r.name, description: r.description ?? '', roleType: r.roleType, scope: r.scope, level: r.level, consoleAccess: r.consoleAccess, posAccess: r.posAccess });
        setOpened(true);
      }}>Edit</Button>
      <Button size="compact-sm" variant={r.active ? 'default' : 'filled'} color={r.active ? 'red' : 'navy.8'} loading={save.isPending && !opened}
              onClick={() => { if (window.confirm(r.active ? `Deactivate the role ${r.name}?` : `Activate the role ${r.name}?`)) save.mutate({ active: !r.active }); }}>
        {r.active ? 'Deactivate' : 'Activate'}
      </Button>
      <Modal opened={opened} onClose={() => setOpened(false)} title={`Edit ${r.name}`}>
        <Stack gap="sm">
          <RoleFields f={f} set={setF} />
          <ErrorLine error={save.error} />
          <Group justify="flex-end">
            <Button variant="default" onClick={() => setOpened(false)}>Cancel</Button>
            <Button color="navy.8" loading={save.isPending} disabled={!f.name.trim()} onClick={() => save.mutate(withScope(f))}>Save</Button>
          </Group>
        </Stack>
      </Modal>
    </Group>
  );
}

function RoleRecord() {
  const base = useBase();
  const id = Number(useParams().id);
  const q = useGet<Role>(Number.isFinite(id) ? `/roles/${id}` : undefined);
  const r = q.data;
  if (q.isError) return <Page><Text c="dimmed">{(q.error as Error).message}. <Anchor component={Link} to={`${base}/roles`}>Back to roles</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/roles`} backLabel="Roles" title={r?.name ?? 'Loading…'}
        status={r && (r.active ? <StatusChip label="Active" tone="good" /> : <StatusChip label="Inactive" tone="neutral" />)}
        facts={r && <>{label(TYPES, r.roleType)} · {label(LEVELS, r.level)} · {label(SCOPES, r.scope)} · signs in to {channels(r)}</>}
        figures={<>
          <Figure label="Applications" value={r ? (r.configured ? String(r.applications) : 'None') : '…'} />
          <Figure label="Users" value={r ? fmtCount(r.users) : '…'} />
          <Figure label="Enabled users" value={r ? fmtCount(r.enabledUsers) : '…'} />
        </>}
        actions={r && <RoleActions r={r} />} />
      <RecordTabs base={`${base}/roles/${id}`} tabs={[{ path: '', label: 'Details' }, { path: 'applications', label: 'Applications' }, { path: 'users', label: 'Users' }]} />
      <Routes>
        <Route index element={r ? <DetailList items={[
          ['Name', r.name], ['Description', r.description || '–'], ['Type', label(TYPES, r.roleType)],
          ['Level', label(LEVELS, r.level)], ['Scope', label(SCOPES, r.scope)], ['Signs in to', channels(r)],
          ['Applications', r.configured ? `${r.applications} ticked` : 'Not configured: its users keep their individual permissions'],
          ['Users', `${fmtCount(r.users)} (${fmtCount(r.enabledUsers)} enabled)`],
        ]} /> : null} />
        <Route path="applications" element={<RoleAccessEditor id={id} />} />
        <Route path="users" element={<RoleUsers id={id} />} />
      </Routes>
    </Page>
  );
}

/** Applications by module, with a checkbox per module that ticks or unticks all of it. */
function RoleAccessEditor({ id }: { id: number }) {
  const q = useGet<AccessModule[]>(`/roles/${id}/access`);
  const qc = useQueryClient();
  const toggle = useMutation({
    mutationFn: (v: { applicationIds: number[]; granted: boolean }) => api.put(`/roles/${id}/access`, v),
    onSuccess: () => qc.invalidateQueries(),
  });
  if (q.isError) return <ErrorLine error={q.error} />;
  const ticked = (q.data ?? []).reduce((n, m) => n + m.applications.filter((a) => a.granted).length, 0);
  return (
    <Stack gap="sm" mt="xs" style={{ flex: 1, minHeight: 0, overflowY: 'auto' }}>
      {!q.isLoading && ticked === 0 && (
        <Alert color="orange" variant="light" p="xs"><Text fz={13}>Nothing is ticked yet, so this role's users keep their older individual permissions.
          Once you tick an application, the role decides access for all its users.</Text></Alert>
      )}
      <ErrorLine error={toggle.error} />
      {(q.data ?? []).map((m) => {
        const on = m.applications.filter((a) => a.granted).length;
        const all = m.applications.length;
        return (
          <Paper key={m.id} withBorder p="sm" radius="sm">
            <Group gap={8} mb={8}>
              <Checkbox size="sm" checked={all > 0 && on === all} indeterminate={on > 0 && on < all} disabled={toggle.isPending || all === 0}
                        label={<Text fw={600} fz={14}>{m.name}</Text>}
                        onChange={() => toggle.mutate({ applicationIds: m.applications.map((a) => a.id), granted: on < all })} />
              <Badge size="xs" variant="light" color="gray">{m.code}</Badge>
              {!m.active && <Badge size="xs" variant="light" color="gray">inactive module</Badge>}
              <Text fz={12} c="dimmed" ml="auto">{on} of {all} ticked</Text>
            </Group>
            <SimpleGrid cols={{ base: 1, sm: 2, lg: 3 }} spacing={6} verticalSpacing={8} pl={28}>
              {m.applications.map((a) => (
                <Checkbox key={a.id} size="sm" checked={a.granted} disabled={toggle.isPending}
                          label={<span>{a.name}{!a.active && <Text span fz={11} c="dimmed"> (inactive)</Text>}</span>}
                          description={a.description || undefined}
                          onChange={(e) => toggle.mutate({ applicationIds: [a.id], granted: e.currentTarget.checked })} />
              ))}
            </SimpleGrid>
          </Paper>
        );
      })}
      {q.isLoading && <Text c="dimmed" fz={13}>Loading…</Text>}
    </Stack>
  );
}

interface RoleUser { id: number; userName?: string; name?: string; enabled: boolean; organization?: string; location?: string }
const ucol = createColumnHelper<RoleUser>();

function RoleUsers({ id }: { id: number }) {
  const base = useBase();
  const q = useGet<RoleUser[]>(`/roles/${id}/users`);
  const columns = useMemo(() => [
    ucol.accessor((u) => u.name || u.userName || `User ${u.id}`, {
      id: 'name', header: 'User · user name', meta: { width: '34%' },
      cell: (c) => <div style={{ minWidth: 0 }}><Anchor component={Link} to={`${base}/${c.row.original.id}`} c="dark.8" fw={600} underline="hover">{c.getValue()}</Anchor>
        <div style={subText}>{c.row.original.userName ?? ''}</div></div>,
    }),
    ucol.accessor((u) => u.organization ?? '–', {
      id: 'org', header: 'Organisation · location', meta: { width: '50%' },
      cell: (c) => <div style={{ minWidth: 0 }}>{c.getValue()}<div style={subText}>{c.row.original.location ?? ''}</div></div>,
    }),
    ucol.accessor((u) => (u.enabled ? 'Enabled' : 'Disabled'), { id: 'state', header: 'Account', meta: { width: '14%' } }),
  ], [base]);
  return <DataTable label="Users" data={q.data ?? []} columns={columns} getRowId={(u) => String(u.id)} loading={q.isLoading} isActive={(u) => u.enabled}
                    footer={`${q.data?.length ?? 0} users hold this role. Change a user's role from their record.`} emptyMessage="No users hold this role." />;
}

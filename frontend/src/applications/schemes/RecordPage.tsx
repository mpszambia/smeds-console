import { Alert, Anchor, Button, Group, Switch, Text, TextInput } from '@mantine/core';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { api } from '@/api/client';
import { FormDialog, type Field } from '@/components/FormDialog';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo, useState } from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { StatusChip } from '@/components/StatusChip';
import { LegacyEmbed } from '@/components/LegacyEmbed';
import { FilterBar, Page } from '@/components/Page';
import { DetailList, Figure, mono, RecordHeader, RecordTabs } from '@/components/Record';
import { formatDate, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';
import {
  KIND_LABELS, useCommodities, useConfiguration, useInputs, useLocations, useParticipants, useScheme, useSchemeFarmers,
  type ConfigOption, type Participant, type SchemeCommodity, type SchemeFarmer, type SchemeInput, type SchemeLocation, type SchemeRecord,
} from './api';
import { genderLabel } from '@/applications/farmers/shared';
import { ActiveChip, KindChips, useBase } from './shared';

const LEGACY = '/restricted/admin/schemes';

/** Opens the scheme in the legacy session so the legacy tabs below show this scheme. */
const primeFor = (id: number) => `${LEGACY}/viewSchemeDetails.jsp?schemeId=${id}`;

/** One scheme: header, then its views. Which operational tabs appear depends on the scheme's kinds. */
export function RecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const r = useScheme(Number.isFinite(id) ? id : undefined);
  const d = r.data;

  if (r.isError) {
    return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  }

  const has = (k: string) => !!d?.kinds.includes(k as never);
  const tabs = [
    { path: '', label: 'Details' },
    { path: 'farmers', label: 'Farmers' },
    { path: 'locations', label: 'Locations' },
    ...(has('credit') || has('input-purchase') || has('input-allocation') || (d?.figures.inputs ?? 0) > 0 ? [{ path: 'inputs', label: 'Inputs' }] : []),
    ...(has('commodity-purchase') || (d?.figures.commodities ?? 0) > 0 ? [{ path: 'commodities', label: 'Commodities' }] : []),
    ...(has('input-allocation') ? [{ path: 'allocations', label: 'Input allocations' }] : []),
    ...(has('credit') ? [{ path: 'credit', label: 'Credit' }] : []),
    { path: 'dashboard', label: 'Dashboard' },
  ];
  const more = [
    { path: 'participants', label: 'Participants' },
    { path: 'contributions', label: 'Farmer contributions' },
    { path: 'biometrics', label: 'Biometrics' },
    { path: 'configuration', label: 'Configuration' },
  ];
  const legacy = (url: string, title: string) => <LegacyEmbed url={`${LEGACY}/${url}`} title={`${title} (legacy page)`} prime={primeFor(id)} />;

  return (
    <Page>
      <RecordHeader
        backTo={`${base}/list`} backLabel="Schemes"
        title={d?.name ?? 'Loading…'}
        status={d && <Group gap={6}><ActiveChip active={d.active} /><KindChips kinds={d.kinds} /></Group>}
        actions={d && <FormDialog mode="edit" title={`Edit ${d.name}`} path={`/schemes/${id}`} fields={SCHEME_EDIT_FIELDS}
                                  initial={{ schemeName: d.name, schemeType: d.type ?? '', farmerVisibility: d.farmerVisibility ?? '', kinds: d.kinds,
                                             schemeCapital: d.capital, creditAmount: d.creditAmount,
                                             autoGeneratePaymentVoucher: d.autoGeneratePaymentVoucher, active: d.active }} />}
        facts={d && <>{d.code && <span style={mono}>{d.code} · </span>}Owner: {d.owner ?? '–'} · since {formatDate(d.created)}</>}
        figures={<>
          <Figure label="Farmers" value={d ? d.figures.farmers.toLocaleString('en-GB') : '…'} />
          <Figure label="Locations" value={d ? String(d.figures.locations) : '…'} />
          <Figure label="Capital" value={d ? formatMoneyShort(d.capital) : '…'} mono />
          <Figure label="Produce bought" value={d ? formatMoneyShort(d.figures.commodityPurchasesValue) : '…'} mono />
          <Figure label="Last purchase" value={d ? formatDate(d.figures.lastCommodityPurchase) : '…'} />
        </>}
      />
      <RecordTabs base={`${base}/${id}`} tabs={tabs} more={more} />

      <Routes>
        <Route index element={d ? <Details d={d} /> : null} />
        <Route path="farmers" element={<Farmers id={id} />} />
        <Route path="locations" element={<Locations id={id} />} />
        <Route path="inputs" element={<Inputs id={id} />} />
        <Route path="commodities" element={<Commodities id={id} />} />
        <Route path="allocations" element={legacy(`input-allocations/sub_allocations.jsp?schemeId=${id}`, 'Input allocations')} />
        <Route path="credit" element={legacy('card-credit/sub_scheme_card_credit.jsp', 'Scheme credit')} />
        <Route path="dashboard" element={legacy(`dashboard/dashboard.jsp?schemeId=${id}`, 'Scheme dashboard')} />
        <Route path="participants" element={<Participants id={id} />} />
        <Route path="contributions" element={legacy('farmer-contributions/sub_scheme_farmer_contributions.jsp', 'Farmer contributions')} />
        <Route path="biometrics" element={legacy('farmer-biometrics/sub_scheme_farmer_biometrics.jsp', 'Biometrics')} />
        <Route path="configuration" element={<Configuration id={id} />} />
      </Routes>
    </Page>
  );
}

function Details({ d }: { d: SchemeRecord }) {
  return (
    <DetailList items={[
      ['Scheme', d.name],
      ['Code', d.code, true],
      ['Owner', d.owner],
      ['Owner type', humanize(d.ownerType)],
      ['Kind', <KindChips kinds={d.kinds} />],
      ['Scheme type', humanize(d.type)],
      ['Capital', formatMoney(d.capital), true],
      ['Credit amount', formatMoney(d.creditAmount), true],
      ['Farmer visibility', humanize(d.farmerVisibility)],
      ['Payment vouchers', d.autoGeneratePaymentVoucher ? 'Generated automatically' : 'Raised by hand'],
      ['Created', formatDate(d.created)],
      ['Status', d.active ? 'Active' : 'Inactive'],
    ]} />
  );
}

const farmerCol = createColumnHelper<SchemeFarmer>();

function Farmers({ id }: { id: number }) {
  const [typed, setTyped] = useState('');
  const [search] = useDebouncedValue(typed, 350);
  const [page, setPage] = useState(0);
  const q = useSchemeFarmers(id, search, page * 100);
  const farmers = useAppPath('farmers', useParams().module);
  const [note, setNote] = useState<string>();
  const remove = useAction();
  const columns = useMemo(() => [
    farmerCol.accessor('name', {
      header: 'Farmer', meta: { width: '26%' },
      cell: (c) => farmers
        ? <Anchor component={Link} to={`${farmers}/${c.row.original.id}`} fw={600} c="dark.8" underline="hover">{c.getValue() || `Farmer ${c.row.original.id}`}</Anchor>
        : <b>{c.getValue()}</b>,
    }),
    farmerCol.accessor((f) => f.nrc ?? '–', { id: 'nrc', header: 'NRC', meta: { width: '15%', mono: true } }),
    farmerCol.accessor((f) => genderLabel(f.gender), { id: 'gender', header: 'Gender', meta: { width: '10%' } }),
    farmerCol.accessor((f) => f.district ?? f.town ?? '–', { id: 'district', header: 'District', meta: { width: '17%' } }),
    farmerCol.accessor('enrolled', { header: 'Enrolled', meta: { width: '16%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    farmerCol.display({ id: 'remove', header: '', meta: { width: '16%', align: 'right' }, cell: (c) => (
      <Button size="compact-xs" variant="subtle" color="red" loading={remove.isPending}
              onClick={() => { if (window.confirm(`Remove ${c.row.original.name} from this scheme?`)) remove.mutate({ method: 'delete', path: `/schemes/${id}/farmers/${c.row.original.id}` }); }}>
        Remove
      </Button>) }),
  ], [farmers, remove, id]);
  const total = q.data?.total ?? 0;
  const to = Math.min(total, (page + 1) * 100);
  return (
    <>
      <FilterBar>
        <TextInput value={typed} onChange={(e) => { setTyped(e.currentTarget.value); setPage(0); }} placeholder="Name or NRC"
                   leftSection={<IconSearch size={15} />} w={260} aria-label="Search the scheme's farmers" />
        <Group gap={8} ml="auto">
          <FormDialog mode="create" title="Enrol a farmer" path={`/schemes/${id}/farmers`} submitLabel="Enrol"
                      fields={[{ name: 'nrc', label: 'Farmer NRC', required: true, placeholder: '123456/12/1' }]}
                      trigger={(open) => <Button size="compact-sm" color="navy.8" onClick={open}>Enrol farmer</Button>} />
          <FormDialog mode="create" title="Enrol a district's farmers" path={`/schemes/${id}/farmers/district`} submitLabel="Enrol all"
                      fields={[{ name: 'districtId', label: 'District', kind: 'select', options: 'districts', required: true,
                                 description: 'Every farmer registered in the district who is not yet on the scheme. Runs in the background.' }]}
                      onSaved={(r) => setNote(`${(r as { queued: number }).queued.toLocaleString('en-GB')} farmers are being enrolled; the count updates over a few minutes.`)}
                      trigger={(open) => <Button size="compact-sm" variant="default" onClick={open}>Enrol a district</Button>} />
        </Group>
      </FilterBar>
      {note && <Alert color="blue" variant="light" mb="xs" withCloseButton onClose={() => setNote(undefined)}>{note}</Alert>}
      {remove.isError && <Alert color="red" variant="light" mb="xs">{(remove.error as Error).message}</Alert>}
      <DataTable label="Scheme farmers" isActive={(r) => r.active} data={q.data?.rows ?? []} columns={columns} getRowId={(f) => String(f.id)} loading={q.isLoading}
                 emptyMessage={search ? 'No farmers on this scheme match.' : 'No farmers enrolled on this scheme yet.'}
                 footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `Rows ${total ? page * 100 + 1 : 0}–${to} of ${total.toLocaleString('en-GB')}`}
                 footerRight={
                   <Group gap={4}>
                     <Button size="compact-xs" variant="subtle" disabled={page === 0} onClick={() => setPage(page - 1)}>‹ Previous</Button>
                     <Button size="compact-xs" variant="subtle" disabled={to >= total} onClick={() => setPage(page + 1)}>Next ›</Button>
                   </Group>
                 } />
    </>
  );
}

const locationCol = createColumnHelper<SchemeLocation>();

function Locations({ id }: { id: number }) {
  const q = useLocations(id);
  const columns = useMemo(() => [
    locationCol.accessor('name', { header: 'Location', meta: { width: '28%' }, cell: (c) => <b>{c.getValue()}</b> }),
    locationCol.accessor((l) => humanize(l.type), { id: 'type', header: 'Type', meta: { width: '16%' } }),
    locationCol.accessor((l) => l.organization ?? '–', { id: 'org', header: 'Organisation', meta: { width: '26%' } }),
    locationCol.accessor((l) => l.town ?? '–', { id: 'town', header: 'Town', meta: { width: '15%' } }),
  ], []);
  return (
    <DataTable label="Scheme locations" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(l) => String(l.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} locations`}
               emptyMessage="No locations are linked to this scheme." />
  );
}

const inputCol = createColumnHelper<SchemeInput>();

function Inputs({ id }: { id: number }) {
  const q = useInputs(id);
  const toggle = useAction();
  const columns = useMemo(() => [
    inputCol.accessor((i) => i.name ?? `Input ${i.inputId}`, { id: 'name', header: 'Input', meta: { width: '40%' }, cell: (c) => <b>{c.getValue()}</b> }),
    inputCol.accessor('allocation', { header: 'Allocation per farmer', meta: { width: '18%', align: 'right' }, cell: (c) => Number(c.getValue()).toLocaleString('en-GB') }),
    inputCol.accessor('cost', { header: 'Scheme cost (K)', meta: { width: '16%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    inputCol.accessor('added', { header: 'Added', meta: { width: '13%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    inputCol.display({ id: 'actions', header: '', meta: { width: '13%', align: 'right' }, cell: (c) => {
      const r = c.row.original;
      return (
        <Group gap={4} justify="flex-end" wrap="nowrap">
          <FormDialog mode="edit" title={`${r.name ?? 'Input'} on this scheme`} path={`/schemes/${id}/inputs/${r.id}`}
                      fields={[{ name: 'schemeCost', label: 'Scheme cost', kind: 'money', required: true }, { name: 'allocationQty', label: 'Allocation per farmer', kind: 'number' }]}
                      initial={{ schemeCost: r.cost, allocationQty: r.allocation }}
                      trigger={(open) => <Button size="compact-xs" variant="light" color="navy.8" onClick={open}>Edit</Button>} />
          <Button size="compact-xs" variant="subtle" color={r.active ? 'red' : 'green'} loading={toggle.isPending}
                  onClick={() => toggle.mutate({ method: 'put', path: `/schemes/${id}/inputs/${r.id}`, body: { active: !r.active } })}>{r.active ? 'Off' : 'On'}</Button>
        </Group>
      );
    } }),
  ], [id, toggle]);
  return (
    <DataTable label="Scheme inputs" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(i) => String(i.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} inputs`}
               footerRight={<FormDialog mode="create" title="Add an input to the scheme" path={`/schemes/${id}/inputs`} submitLabel="Add"
                                        fields={[{ name: 'inputId', label: 'Input', kind: 'select', options: 'inputs', required: true },
                                                 { name: 'price', label: 'Scheme cost', kind: 'money', required: true },
                                                 { name: 'allocation', label: 'Allocation per farmer', kind: 'number', description: 'For input-allocation schemes' }]} />}
               emptyMessage="No inputs are set up for this scheme." />
  );
}

const commodityCol = createColumnHelper<SchemeCommodity>();

function Commodities({ id }: { id: number }) {
  const q = useCommodities(id);
  const toggle = useAction();
  const columns = useMemo(() => [
    commodityCol.accessor((c) => c.name ?? `Commodity ${c.commodityId}`, { id: 'name', header: 'Commodity', meta: { width: '44%' }, cell: (c) => <b>{c.getValue()}</b> }),
    commodityCol.accessor('price', { header: 'Purchase price (K)', meta: { width: '20%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    commodityCol.accessor('added', { header: 'Added', meta: { width: '18%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    commodityCol.display({ id: 'actions', header: '', meta: { width: '18%', align: 'right' }, cell: (c) => {
      const r = c.row.original;
      return (
        <Group gap={4} justify="flex-end" wrap="nowrap">
          <FormDialog mode="edit" title={`${r.name ?? 'Commodity'} on this scheme`} path={`/schemes/${id}/commodities/${r.id}`}
                      fields={[{ name: 'purchasePrice', label: 'Purchase price', kind: 'money', required: true }]} initial={{ purchasePrice: r.price }}
                      trigger={(open) => <Button size="compact-xs" variant="light" color="navy.8" onClick={open}>Edit</Button>} />
          <Button size="compact-xs" variant="subtle" color={r.active ? 'red' : 'green'} loading={toggle.isPending}
                  onClick={() => toggle.mutate({ method: 'put', path: `/schemes/${id}/commodities/${r.id}`, body: { active: !r.active } })}>{r.active ? 'Off' : 'On'}</Button>
        </Group>
      );
    } }),
  ], [id, toggle]);
  return (
    <DataTable label="Scheme commodities" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(c) => String(c.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} commodities`}
               footerRight={<FormDialog mode="create" title="Add a commodity to the scheme" path={`/schemes/${id}/commodities`} submitLabel="Add"
                                        fields={[{ name: 'commodityId', label: 'Commodity', kind: 'select', options: 'commodities', required: true },
                                                 { name: 'price', label: 'Purchase price', kind: 'money', required: true }]} />}
               emptyMessage="No commodities are set up for this scheme." />
  );
}

export const SCHEME_TYPES = [
  { value: 'INPUT_PURCHASE', label: 'Input purchase' }, { value: 'INPUT_ALLOCATION', label: 'Input allocation' },
  { value: 'COMMODITY_PURCHASE', label: 'Commodity purchase' }, { value: 'CREDIT_SCHEME', label: 'Credit' }, { value: 'OUT_GROWER', label: 'Out-grower' },
];
export const VISIBILITY = [
  { value: 'LOCATION', label: 'Location' }, { value: 'DISTRICT', label: 'District' }, { value: 'PROVINCE', label: 'Province' }, { value: 'NATIONAL', label: 'National' },
];
export const KIND_OPTIONS = (Object.keys(KIND_LABELS) as (keyof typeof KIND_LABELS)[]).map((k) => ({ value: k, label: KIND_LABELS[k] }));

const SCHEME_EDIT_FIELDS: Field[] = [
  { name: 'schemeName', label: 'Name', required: true },
  { name: 'schemeType', label: 'Main type', kind: 'select', options: SCHEME_TYPES, required: true },
  { name: 'kinds', label: 'What the scheme does', kind: 'multiselect', options: KIND_OPTIONS, description: 'Decides which tabs and POS functions the scheme has' },
  { name: 'farmerVisibility', label: 'Farmer visibility', kind: 'select', options: VISIBILITY, required: true },
  { name: 'schemeCapital', label: 'Capital', kind: 'money' },
  { name: 'creditAmount', label: 'Credit amount per farmer', kind: 'money' },
  { name: 'autoGeneratePaymentVoucher', label: 'Raise payment vouchers automatically', kind: 'switch' },
  { name: 'active', label: 'Active', kind: 'switch' },
];

type Action = { method: 'put' | 'post' | 'delete'; path: string; body?: unknown };

/** A button's call to the API; refreshes the screen's data afterwards. */
function useAction() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (a: Action) => (a.method === 'delete' ? api.delete(a.path) : a.method === 'put' ? api.put(a.path, a.body) : api.post(a.path, a.body)),
    onSuccess: () => qc.invalidateQueries(),
  });
}

const participantCol = createColumnHelper<Participant>();

/** Contracts taking part in the scheme, and the owner's other contracts that can be added. */
function Participants({ id }: { id: number }) {
  const q = useParticipants(id);
  const act = useAction();
  const contracts = useAppPath('contracts', useParams().module);
  const columns = useMemo(() => [
    participantCol.accessor((p) => p.contractNumber ?? `Contract ${p.contractId}`, { id: 'number', header: 'Contract', meta: { width: '16%', mono: true },
      cell: (c) => (contracts ? <Anchor component={Link} to={`${contracts}/${c.row.original.contractId}`} fw={600} c="dark.8" underline="hover">{c.getValue()}</Anchor> : c.getValue()) }),
    participantCol.accessor((p) => humanize(p.contractType), { id: 'type', header: 'Contract type', meta: { width: '18%' } }),
    participantCol.accessor((p) => p.contractor ?? '–', { id: 'contractor', header: 'Contractor', meta: { width: '22%' }, cell: (c) => <b>{c.getValue()}</b> }),
    participantCol.accessor((p) => p.client ?? '–', { id: 'client', header: 'Client', meta: { width: '20%' } }),
    participantCol.accessor((p) => (p.onScheme ? 'On the scheme' : 'Not on the scheme'), { id: 'state', header: 'Scheme', meta: { width: '12%' },
      cell: (c) => <StatusChip label={c.getValue()} tone={c.row.original.onScheme ? 'good' : 'neutral'} /> }),
    participantCol.display({ id: 'action', header: '', meta: { width: '12%', align: 'right' }, cell: (c) => {
      const p = c.row.original;
      return p.onScheme
        ? <Button size="compact-xs" variant="subtle" color="red" loading={act.isPending} onClick={() => act.mutate({ method: 'delete', path: `/schemes/${id}/participants/${p.contractId}` })}>Remove</Button>
        : <Button size="compact-xs" variant="light" color="navy.8" loading={act.isPending} onClick={() => act.mutate({ method: 'post', path: `/schemes/${id}/participants`, body: { contractId: p.contractId } })}>Add</Button>;
    } }),
  ], [id, act, contracts]);
  const on = (q.data ?? []).filter((p) => p.onScheme).length;
  return (
    <>
      {act.isError && <Alert color="red" variant="light" mb="xs">{(act.error as Error).message}</Alert>}
      <DataTable label="Scheme participants" isActive={(p) => p.onScheme} data={q.data ?? []} columns={columns} getRowId={(p) => String(p.contractId)} loading={q.isLoading}
                 footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${on} of ${q.data?.length ?? 0} contracts on the scheme`}
                 emptyMessage="The scheme owner has no contracts to add." />
    </>
  );
}

/** Scheme options, each switched on or off. */
function Configuration({ id }: { id: number }) {
  const q = useConfiguration(id);
  const act = useAction();
  return (
    <>
      {act.isError && <Alert color="red" variant="light" mb="xs">{(act.error as Error).message}</Alert>}
      <DetailList items={(q.data ?? []).map((o: ConfigOption) => [
        o.label,
        <Group gap="sm" wrap="nowrap" key={o.configId}>
          <Switch checked={o.enabled} disabled={act.isPending} onChange={(e) => act.mutate({ method: 'put', path: `/schemes/${id}/configuration/${o.configId}`, body: { enabled: e.currentTarget.checked } })} />
          <Text fz={13} c="dimmed">{o.description}</Text>
        </Group>,
      ])} />
      {q.isError && <Text c="dimmed">Could not load: {(q.error as Error).message}</Text>}
    </>
  );
}

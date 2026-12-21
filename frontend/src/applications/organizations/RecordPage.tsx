import { Anchor, Button, Group, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconBuildingStore, IconSearch } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo, useState } from 'react';
import { useOrgPreset } from './preset';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { genderLabel } from '@/applications/farmers/shared';
import { DataTable } from '@/components/DataTable';
import { LegacyEmbed } from '@/components/LegacyEmbed';
import { FilterBar, Page } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';
import {
  typeLabel, useLinkages, useLocations, useMembers, useOrg, useSales, useSchemes,
  type Linkage, type Location, type Member, type OrgRecord, type Sale, type SchemeOwned,
} from './api';
import { typeLabel as contractTypeLabel } from '@/applications/contracts/api';
import { LinkageMap } from './LinkageMap';
import { useBase } from './shared';

const LEGACY = '/restricted/admin/organizations';

/** One organisation: header with figures, then its views. */
export function RecordPage() {
  const preset = useOrgPreset();
  const base = useBase();
  const { module } = useParams();
  const id = Number(useParams().id);
  const r = useOrg(Number.isFinite(id) ? id : undefined);
  const d = r.data;
  const retailers = useAppPath('sme-retailers', module);

  if (r.isError) {
    return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  }
  const legacy = (url: string, title: string) =>
    <LegacyEmbed url={`${LEGACY}/${url}`} title={`${title} (legacy page)`} prime={`${LEGACY}/viewOrganizationProfile.jsp?organizationId=${id}`} />;

  return (
    <Page>
      <RecordHeader
        backTo={`${base}/list`} backLabel={preset?.title ?? 'Organizations'}
        title={d?.name ?? 'Loading…'}
        status={d && (d.active ? <StatusChip label="Active" tone="good" /> : <StatusChip label="Inactive" tone="neutral" />)}
        actions={d?.type === 'AGRO_DEALER' && retailers &&
          <Button component={Link} to={`${retailers}/${id}`} size="compact-sm" variant="default" leftSection={<IconBuildingStore size={14} />}>Open as SME retailer</Button>}
        facts={d && <>{typeLabel(d.type)}{d.code ? ` · ${d.code}` : ''}{d.district || d.town ? ` · ${[d.town, d.district].filter(Boolean).join(', ')}` : ''}{d.contact ? ` · Contact: ${d.contact}` : ''}</>}
        figures={<>
          <Figure label="Locations" value={d ? String(d.figures.locations) : '…'} />
          <Figure label="Affiliated farmers" value={d ? d.figures.farmers.toLocaleString('en-GB') : '…'} />
          <Figure label="Sales at its outlets" value={d ? formatMoneyShort(d.figures.salesValue) : '…'} mono />
          <Figure label="Produce bought" value={d ? formatMoneyShort(d.figures.produceBought) : '…'} mono />
          <Figure label="Schemes owned" value={d ? String(d.figures.schemesOwned) : '…'} />
        </>}
      />
      <RecordTabs base={`${base}/${id}`}
        tabs={[
          { path: '', label: 'Details' },
          { path: 'locations', label: 'Locations' },
          { path: 'farmers', label: 'Farmers' },
          ...((d?.figures.schemesOwned ?? 0) > 0 ? [{ path: 'schemes', label: 'Schemes' }] : []),
          { path: 'linkages', label: 'Linkages' },
          { path: 'sales', label: 'Sales' },
          { path: 'dashboard', label: 'Dashboard' },
        ]}
        more={[
          { path: 'services', label: 'Services' },
          { path: 'inputs', label: 'Inputs' },
          { path: 'commodities', label: 'Commodities' },
        ]} />
      <Routes>
        <Route index element={d ? <Details d={d} /> : null} />
        <Route path="locations" element={<Locations id={id} />} />
        <Route path="farmers" element={<Farmers id={id} />} />
        <Route path="schemes" element={<Schemes id={id} />} />
        <Route path="linkages" element={d ? <Linkages org={d} /> : null} />
        <Route path="sales" element={<Sales id={id} />} />
        <Route path="dashboard" element={legacy(`dashboard/sub_operations_dashboard.jsp?organizationId=${id}`, 'Organisation dashboard')} />
        <Route path="services" element={legacy(`services/services.jsp?organizationId=${id}`, 'Services')} />
        <Route path="inputs" element={legacy(`inputs/inputs.jsp?organizationId=${id}`, 'Inputs')} />
        <Route path="commodities" element={legacy(`commodities/commodities.jsp?organizationId=${id}`, 'Commodities')} />
      </Routes>
    </Page>
  );
}

function Details({ d }: { d: OrgRecord }) {
  return (
    <DetailList items={[
      ['Name', d.name],
      ['Short name', d.shortName],
      ['Type', typeLabel(d.type)],
      ['Code', d.code, true],
      ['Point of contact', d.contact],
      ['Phone', d.contactPhone, true],
      ['Email', d.contactEmail],
      ['Company registration', d.companyRegistration, true],
      ['Main location', [d.town, d.district].filter(Boolean).join(', ') || '–'],
      ['Onboarded', formatDate(d.onboarded)],
      ['Schemes owned', String(d.figures.schemesOwned)],
      ['Description', d.description],
    ]} />
  );
}

const locCol = createColumnHelper<Location>();

function Locations({ id }: { id: number }) {
  const q = useLocations(id);
  const locations = useAppPath('locations', useParams().module);
  const columns = useMemo(() => [
    locCol.accessor('name', {
      header: 'Location', meta: { width: '28%' },
      cell: (c) => locations
        ? <Anchor component={Link} to={`${locations}/${c.row.original.id}`} fw={600} c="dark.8" underline="hover">{c.getValue()}</Anchor>
        : <b>{c.getValue()}</b>,
    }),
    locCol.accessor((l) => humanize(l.type), { id: 'type', header: 'Type', meta: { width: '16%' } }),
    locCol.accessor((l) => l.town ?? '–', { id: 'town', header: 'Town', meta: { width: '16%' } }),
    locCol.accessor((l) => l.district ?? '–', { id: 'district', header: 'District', meta: { width: '16%' } }),
    locCol.accessor((l) => l.street ?? '–', { id: 'street', header: 'Street', meta: { width: '24%' } }),
  ], [locations]);
  return (
    <DataTable label="Locations" data={q.data ?? []} columns={columns} getRowId={(l) => String(l.id)} isActive={(l) => l.active} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} locations`}
               emptyMessage="No locations registered for this organisation." />
  );
}

const memberCol = createColumnHelper<Member>();

function Farmers({ id }: { id: number }) {
  const [typed, setTyped] = useState('');
  const [search] = useDebouncedValue(typed, 350);
  const [page, setPage] = useState(0);
  const q = useMembers(id, search, page * 100);
  const farmers = useAppPath('farmers', useParams().module);
  const columns = useMemo(() => [
    memberCol.accessor('name', {
      header: 'Farmer', meta: { width: '30%' },
      cell: (c) => farmers
        ? <Anchor component={Link} to={`${farmers}/${c.row.original.id}`} fw={600} c="dark.8" underline="hover">{c.getValue() || `Farmer ${c.row.original.id}`}</Anchor>
        : <b>{c.getValue()}</b>,
    }),
    memberCol.accessor((f) => f.nrc ?? '–', { id: 'nrc', header: 'NRC', meta: { width: '18%', mono: true } }),
    memberCol.accessor((f) => genderLabel(f.gender), { id: 'gender', header: 'Gender', meta: { width: '12%' } }),
    memberCol.accessor((f) => f.town ?? '–', { id: 'town', header: 'Town', meta: { width: '20%' } }),
    memberCol.accessor('since', { header: 'Member since', meta: { width: '20%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [farmers]);
  const total = q.data?.total ?? 0;
  const to = Math.min(total, (page + 1) * 100);
  return (
    <>
      <FilterBar>
        <TextInput value={typed} onChange={(e) => { setTyped(e.currentTarget.value); setPage(0); }} placeholder="Name or NRC"
                   leftSection={<IconSearch size={15} />} w={260} aria-label="Search the organisation's farmers" />
      </FilterBar>
      <DataTable label="Affiliated farmers" data={q.data?.rows ?? []} columns={columns} getRowId={(f) => String(f.id)} isActive={(f) => f.active}
                 loading={q.isLoading} emptyMessage={search ? 'No member farmers match.' : 'No farmers are affiliated with this organisation.'}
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

const schemeCol = createColumnHelper<SchemeOwned>();

function Schemes({ id }: { id: number }) {
  const q = useSchemes(id);
  const schemes = useAppPath('schemes', useParams().module);
  const columns = useMemo(() => [
    schemeCol.accessor('name', {
      header: 'Scheme', meta: { width: '40%' },
      cell: (c) => schemes
        ? <Anchor component={Link} to={`${schemes}/${c.row.original.id}`} fw={600} c="dark.8" underline="hover">{c.getValue()}</Anchor>
        : <b>{c.getValue()}</b>,
    }),
    schemeCol.accessor((s) => s.code ?? '–', { id: 'code', header: 'Code', meta: { width: '22%', mono: true } }),
    schemeCol.accessor('farmers', { header: 'Farmers', meta: { width: '16%', align: 'right' }, cell: (c) => c.getValue().toLocaleString('en-GB') }),
    schemeCol.accessor('created', { header: 'Since', meta: { width: '22%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [schemes]);
  return (
    <DataTable label="Schemes owned" data={q.data ?? []} columns={columns} getRowId={(s) => String(s.id)} isActive={(s) => s.active} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} schemes`}
               emptyMessage="This organisation owns no schemes." />
  );
}

const linkCol = createColumnHelper<Linkage>();

/** Partners from contracts: the map on top, every linkage in the table below. */
function Linkages({ org }: { org: OrgRecord }) {
  const q = useLinkages(org.id);
  const base = useBase();
  const contracts = useAppPath('contracts', useParams().module);
  const columns = useMemo(() => [
    linkCol.accessor('partner', {
      header: 'Partner', meta: { width: '34%' },
      cell: (c) => <Anchor component={Link} to={`${base}/${c.row.original.partnerId}/linkages`} fw={600} c="dark.8" underline="hover">{c.getValue()}</Anchor>,
    }),
    linkCol.accessor((l) => contractTypeLabel(l.contractType), { id: 'ctype', header: 'Contract type', meta: { width: '20%' } }),
    linkCol.accessor('contracts', {
      header: 'Contracts', meta: { width: '9%', align: 'right' },
      cell: (c) => contracts
        ? <Anchor component={Link} to={`${contracts}/list?view=all&q=${encodeURIComponent(c.row.original.partner)}`} underline="hover">{c.getValue()}</Anchor>
        : c.getValue(),
    }),
    linkCol.accessor('current', { header: 'Current', meta: { width: '8%', align: 'right' } }),
    linkCol.accessor('value', { header: 'Value (K)', meta: { width: '12%', align: 'right', mono: true }, cell: (c) => (Number(c.getValue()) ? formatMoney(c.getValue(), false) : '–') }),
    linkCol.accessor('latest', { header: 'Latest', meta: { width: '10%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [base, contracts]);
  const rows = q.data ?? [];
  const suppliers = new Set(rows.filter((l) => l.direction === 'FROM_CONTRACTOR').map((l) => l.partnerId)).size;
  const clients = new Set(rows.filter((l) => l.direction === 'TO_CLIENT').map((l) => l.partnerId)).size;
  return (
    <>
      <div style={{ flex: '0 0 auto', height: 330, border: '1px solid #DDE2E5', borderRadius: 8, background: '#fff', overflow: 'hidden', position: 'relative' }}>
        {q.isLoading && <Text c="dimmed" p="md">Loading…</Text>}
        {q.isError && <Text c="red" p="md">Could not load: {(q.error as Error).message}</Text>}
        {q.data && rows.length === 0 && <Text c="dimmed" p="md">No contracts link this organisation to a partner yet.</Text>}
        {q.data && rows.length > 0 && <LinkageMap org={org} linkages={rows} basePath={base} contractsPath={contracts} />}
        {q.data && rows.length > 0 && (
          <div style={{ position: 'absolute', top: 8, left: 12, right: 12, display: 'flex', justifyContent: 'space-between', fontSize: 12, color: '#5B6770', pointerEvents: 'none' }}>
            <span>Suppliers ({suppliers}) → </span><span>→ Clients ({clients})</span>
          </div>
        )}
      </div>
      <DataTable label="Linkages" data={rows} columns={columns} getRowId={(l) => `${l.direction}-${l.partnerId}-${l.contractType}`} loading={q.isLoading}
                 footer={q.isError ? '' : `${rows.length} linkages with ${suppliers + clients} partners · built from contracts (contractor supplies client)`}
                 emptyMessage="No contracts link this organisation to a partner yet." />
    </>
  );
}

const saleCol = createColumnHelper<Sale>();

function Sales({ id }: { id: number }) {
  const q = useSales(id);
  const farmers = useAppPath('farmers', useParams().module);
  const columns = useMemo(() => [
    saleCol.accessor('date', { header: 'Date', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    saleCol.accessor((s) => s.outlet ?? '–', { id: 'outlet', header: 'Outlet', meta: { width: '22%' } }),
    saleCol.accessor((s) => s.farmer || '–', {
      id: 'farmer', header: 'Farmer', meta: { width: '24%' },
      cell: (c) => c.row.original.farmerId && farmers
        ? <Anchor component={Link} to={`${farmers}/${c.row.original.farmerId}`} fw={600} c="dark.8" underline="hover">{c.getValue()}</Anchor>
        : c.getValue(),
    }),
    saleCol.accessor('items', { header: 'Items', meta: { width: '8%', align: 'right' } }),
    saleCol.accessor('total', { header: 'Total (K)', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    saleCol.accessor((s) => humanize(s.status), { id: 'status', header: 'Status', meta: { width: '18%', nowrap: true } }),
  ], [farmers]);
  const total = (q.data ?? []).reduce((n, s) => n + Number(s.total), 0);
  return (
    <DataTable label="Sales at the organisation's outlets" data={q.data ?? []} columns={columns} getRowId={(s) => String(s.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} sales · ${formatMoney(total)}${(q.data?.length ?? 0) >= 1000 ? ' · latest 1,000 shown' : ''}`}
               emptyMessage="No retail sales at this organisation's outlets." />
  );
}

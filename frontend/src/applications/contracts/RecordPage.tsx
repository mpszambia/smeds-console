import { Anchor, Text } from '@mantine/core';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { ContractDashboard, EditContractButton, ProductsTab } from './ContractWrites';
import { Page } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { formatDate, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';
import { typeLabel, useContract, useTransactions, type ContractRecord, type Transaction } from './api';
import { contractValue, ContractStatusChip, useBase } from './shared';

/** One contract: header with its terms and progress, then Details, Products, Transactions and the dashboard. */
export function RecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const r = useContract(Number.isFinite(id) ? id : undefined);
  const d = r.data;
  const c = d?.contract;

  if (r.isError) {
    return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  }

  return (
    <Page>
      <RecordHeader
        backTo={`${base}/list`} backLabel="Contracts"
        title={c ? c.number : 'Loading…'}
        status={c && <ContractStatusChip status={c.status} />}
        actions={d && <EditContractButton id={id} d={d} />}
        facts={c && <>{typeLabel(c.type)} · {c.client ?? '–'} (client) with {c.contractor ?? '–'} (contractor) · effective {formatDate(c.effective)}</>}
        figures={<>
          <Figure label="Agreed volume" value={c ? (Number(c.volume) ? `${Number(c.volume).toLocaleString('en-GB')} ${c.uom ? humanize(c.uom) : ''}`.trim() : '–') : '…'} />
          <Figure label="Unit price" value={c ? (Number(c.unitPrice) ? formatMoney(c.unitPrice) : '–') : '…'} mono />
          <Figure label="Contract value" value={c ? (contractValue(c) ? formatMoneyShort(contractValue(c)) : '–') : '…'} mono />
          <Figure label="Transacted" value={d ? formatMoneyShort(d.figures.value) : '…'} mono />
          <Figure label="Last transaction" value={d ? formatDate(d.figures.lastTransaction) : '…'} />
        </>}
      />
      <RecordTabs base={`${base}/${id}`} tabs={[
        { path: '', label: 'Details' },
        { path: 'products', label: 'Products' },
        { path: 'transactions', label: 'Transactions' },
        { path: 'dashboard', label: 'Dashboard' },
      ]} />
      <Routes>
        <Route index element={d ? <Details d={d} /> : null} />
        <Route path="products" element={<ProductsTab id={id} />} />
        <Route path="transactions" element={<Transactions id={id} />} />
        <Route path="dashboard" element={<ContractDashboard id={id} />} />
      </Routes>
    </Page>
  );
}

function Details({ d }: { d: ContractRecord }) {
  const c = d.contract;
  return (
    <DetailList items={[
      ['Contract number', c.number, true],
      ['Type', typeLabel(c.type)],
      ['Client', c.client],
      ['Contractor', c.contractor],
      ['Service', c.service],
      ['Product type', humanize(c.productType)],
      ['Effective date', formatDate(c.effective)],
      ['Duration', c.duration != null ? String(c.duration) : '–'],
      ['Agreed volume', `${Number(c.volume).toLocaleString('en-GB')} ${c.uom ? humanize(c.uom) : ''}`.trim()],
      ['Unit price', formatMoney(c.unitPrice), true],
      ['Transaction type', humanize(d.transactionType)],
      ['Syndicated', c.syndicated ? 'Yes' : 'No'],
      ['Status', humanize(c.status)],
      ['Registered', formatDate(d.created)],
      ['Description', c.description],
    ]} />
  );
}

const txCol = createColumnHelper<Transaction>();

function Transactions({ id }: { id: number }) {
  const q = useTransactions(id);
  const farmers = useAppPath('farmers', useParams().module);
  const columns = useMemo(() => [
    txCol.accessor('date', { header: 'Date', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    txCol.accessor((t) => t.product ?? '–', { id: 'product', header: 'Product', meta: { width: '20%' } }),
    txCol.accessor((t) => t.farmer || '–', {
      id: 'farmer', header: 'Beneficiary', meta: { width: '20%' },
      cell: (c) => c.row.original.farmerId && farmers
        ? <Anchor component={Link} to={`${farmers}/${c.row.original.farmerId}`} fw={600} c="dark.8" underline="hover">{c.getValue()}</Anchor>
        : c.getValue(),
    }),
    txCol.accessor((t) => t.location ?? '–', { id: 'location', header: 'Location', meta: { width: '18%' } }),
    txCol.accessor('quantity', { header: 'Quantity', meta: { width: '10%', align: 'right' }, cell: (c) => Number(c.getValue()).toLocaleString('en-GB') }),
    txCol.accessor('value', { header: 'Value (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    txCol.accessor((t) => humanize(t.status), { id: 'status', header: 'Status', meta: { width: '12%', nowrap: true } }),
  ], [farmers]);
  const total = (q.data ?? []).reduce((n, t) => n + Number(t.value), 0);
  return (
    <DataTable label="Contract transactions" data={q.data ?? []} columns={columns} getRowId={(t) => `${t.id}-${t.product}`} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} lines · ${formatMoney(total)}${(q.data?.length ?? 0) >= 1000 ? ' · latest 1,000 shown' : ''}`}
               emptyMessage="No transactions under this contract yet." />
  );
}


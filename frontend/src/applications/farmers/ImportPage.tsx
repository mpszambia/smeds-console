import { Alert, Button, FileInput, Group, Paper, Select, Stack, Text } from '@mantine/core';
import { useMutation } from '@tanstack/react-query';
import { IconDownload, IconFileSpreadsheet } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo, useState } from 'react';
import { readSheet } from 'read-excel-file/browser';
import writeXlsxFile, { type Row } from 'write-excel-file/browser';
import { api } from '@/api/client';
import { DataTable } from '@/components/DataTable';
import { useChoices } from '@/components/FormDialog';
import { Page, PageHeader } from '@/components/Page';
import { StatusChip } from '@/components/StatusChip';
import { FarmerLink } from './shared';

/**
 * Register farmers from an Excel file. The browser reads the sheet; the server checks every row (format, duplicates in
 * the file and in SMEDS, town by name) and registers only after the user has seen the check and confirmed.
 */

const COLUMNS: { key: string; title: string; example: string }[] = [
  { key: 'firstName', title: 'First name', example: 'Mutale' },
  { key: 'lastName', title: 'Last name', example: 'Banda' },
  { key: 'nrc', title: 'NRC', example: '123456/12/1' },
  { key: 'gender', title: 'Gender', example: 'Female' },
  { key: 'dob', title: 'Date of birth', example: '1985-03-14' },
  { key: 'phone', title: 'Mobile number', example: '0971234567' },
  { key: 'address', title: 'Address', example: 'Plot 12, Chisamba' },
  { key: 'email', title: 'Email', example: '' },
  { key: 'coopId', title: 'Co-op member number', example: '' },
];

/** Header text → field, tolerant of case, spacing and a few common names. */
const ALIASES: Record<string, string> = {
  firstname: 'firstName', givenname: 'firstName', lastname: 'lastName', surname: 'lastName', nrc: 'nrc', nrcnumber: 'nrc',
  gender: 'gender', sex: 'gender', dateofbirth: 'dob', dob: 'dob', birthdate: 'dob', mobilenumber: 'phone', mobile: 'phone',
  phone: 'phone', phonenumber: 'phone', address: 'address', email: 'email', coopmembernumber: 'coopId', coopid: 'coopId',
};

type Raw = Record<string, string> & { row: number };

interface ImportRow { row: number; ok: boolean; message: string; farmerId?: number; name: string; nrc?: string; phone?: string; town?: string }
interface ImportResult { rows: number; valid: number; registered: number; failed: number; results: ImportRow[] }

function cellText(v: unknown): string {
  if (v === null || v === undefined) return '';
  if (v instanceof Date) {
    return `${v.getUTCFullYear()}-${String(v.getUTCMonth() + 1).padStart(2, '0')}-${String(v.getUTCDate()).padStart(2, '0')}`;
  }
  return String(v).trim();
}

async function readFarmers(file: File): Promise<{ rows: Raw[]; missing: string[] }> {
  const sheet = await readSheet(file);
  const header = (sheet[0] ?? []).map((h) => ALIASES[cellText(h).toLowerCase().replace(/[^a-z]/g, '')]);
  const missing = ['firstName', 'lastName', 'nrc', 'gender', 'phone']
    .filter((k) => !header.includes(k)).map((k) => COLUMNS.find((c) => c.key === k)!.title);
  const rows: Raw[] = [];
  sheet.slice(1).forEach((cells, i) => {
    const r = { row: i + 2 } as Raw;
    header.forEach((key, c) => { if (key) r[key] = cellText(cells[c]); });
    if (COLUMNS.some((c) => r[c.key])) rows.push(r);
  });
  return { rows, missing };
}

async function downloadTemplate() {
  const head: Row = COLUMNS.map((c) => ({ value: c.title, fontWeight: 'bold' as const }));
  const example: Row = COLUMNS.map((c) => ({ value: c.example, type: String }));
  const data: Row[] = [head, example];
  await writeXlsxFile(data, { columns: COLUMNS.map(() => ({ width: 20 })) }).toFile('SMEDS beneficiary import template.xlsx');
}

const col = createColumnHelper<ImportRow>();

export function ImportPage() {
  const [file, setFile] = useState<File | null>(null);
  const [rows, setRows] = useState<Raw[]>([]);
  const [readError, setReadError] = useState<string>();
  const [organizationId, setOrganizationId] = useState<string | null>(null);
  const [checked, setChecked] = useState<ImportResult>();
  const [done, setDone] = useState<ImportResult>();
  const choices = useChoices();

  const run = useMutation({
    mutationFn: ({ commit, list }: { commit: boolean; list: Raw[] }) =>
      api.post<ImportResult>('/farmers/import', { organizationId: organizationId ? Number(organizationId) : undefined, commit, rows: list }),
    onSuccess: (r, v) => (v.commit ? setDone(r) : setChecked(r)),
  });

  const choose = async (f: File | null) => {
    setFile(f); setRows([]); setChecked(undefined); setDone(undefined); setReadError(undefined); run.reset();
    if (!f) return;
    try {
      const { rows: read, missing } = await readFarmers(f);
      if (missing.length) { setReadError(`The first row must name the columns. Missing: ${missing.join(', ')}.`); return; }
      if (!read.length) { setReadError('The sheet has no beneficiary rows under the header row.'); return; }
      setRows(read);
      run.mutate({ commit: false, list: read });
    } catch (e) {
      setReadError(`Could not read the file: ${(e as Error).message}`);
    }
  };

  const shown = done ?? checked;
  const columns = useMemo(() => [
    col.accessor('row', { header: 'Row', meta: { width: '7%', align: 'right' } }),
    col.accessor('name', { header: 'Beneficiary', meta: { width: '22%' },
      cell: (c) => (c.row.original.farmerId ? <FarmerLink id={c.row.original.farmerId} name={c.getValue()} /> : <b>{c.getValue() || '–'}</b>) }),
    col.accessor((r) => r.nrc ?? '–', { id: 'nrc', header: 'NRC', meta: { width: '14%', mono: true } }),
    col.accessor((r) => r.phone ?? '–', { id: 'phone', header: 'Mobile', meta: { width: '13%', mono: true } }),
    col.accessor((r) => r.town ?? '–', { id: 'town', header: 'Town', meta: { width: '13%' } }),
    col.accessor('message', { header: 'Check', meta: { width: '31%' },
      cell: (c) => (c.row.original.ok ? <StatusChip label={c.getValue()} tone="good" /> : <Text fz={13} c="red.8">{c.getValue()}</Text>) }),
  ], []);
  const ready = (checked?.results ?? []).filter((r) => r.ok).map((r) => r.row);

  return (
    <Page>
      <PageHeader title="Import beneficiaries" description="Register beneficiaries from an Excel file" />
      <Paper withBorder p="md" mb="md">
        <Stack gap="sm">
          <Text fz={14}>
            Use the template: one beneficiary per row, column names in the first row. Required: first name, last name, NRC (123456/12/1),
            gender and mobile number. Beneficiaries take the town of the organisation's head office. Verify the data and click Register to complete the import process.
          </Text>
          <Group align="flex-end">
            <Button variant="default" leftSection={<IconDownload size={15} />} onClick={() => void downloadTemplate()}>Download template</Button>
            <Select label="Member of" placeholder="My organisation" data={choices.data?.organizations ?? []} searchable clearable w={300}
                    value={organizationId} onChange={(v) => { setOrganizationId(v); setChecked(undefined); setDone(undefined); if (rows.length) run.mutate({ commit: false, list: rows }); }} />
            <FileInput label="Excel file" placeholder="Choose a .xlsx file" accept=".xlsx" value={file} onChange={(f) => void choose(f)} w={300}
                       leftSection={<IconFileSpreadsheet size={15} />} clearable />
          </Group>
          {readError && <Alert color="red" variant="light">{readError}</Alert>}
          {run.isError && <Alert color="red" variant="light">{(run.error as Error).message}</Alert>}
          {checked && !done && (
            <Group justify="space-between">
              <Text fz={14}><b>{checked.valid}</b> of {checked.rows} rows ready{checked.failed ? <>, <b>{checked.failed}</b> with problems (fix them in the file and choose it again, or register the ready ones now)</> : ''}.</Text>
              <Button color="navy.8" disabled={!ready.length} loading={run.isPending}
                      onClick={() => run.mutate({ commit: true, list: rows.filter((r) => ready.includes(r.row)) })}>
                Register {ready.length} {ready.length === 1 ? 'beneficiary' : 'beneficiaries'}
              </Button>
            </Group>
          )}
          {done && <Alert color={done.failed ? 'yellow' : 'green'} variant="light">Registered {done.registered} of {done.rows} beneficiaries{done.failed ? `; ${done.failed} could not be registered (see below)` : ''}.</Alert>}
        </Stack>
      </Paper>
      {shown && (
        <DataTable label="Import check" data={shown.results} columns={columns} getRowId={(r) => String(r.row)} isActive={(r) => r.ok}
                   loading={run.isPending} footer={`${shown.results.length} rows`} />
      )}
    </Page>
  );
}

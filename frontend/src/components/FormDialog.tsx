import { humanize } from '../lib/format';
import { Alert, Button, Group, Modal, MultiSelect, NumberInput, Select, Stack, Switch, Textarea, TextInput } from '@mantine/core';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { IconPencil, IconPlus } from '@tabler/icons-react';
import { useEffect, useMemo, useState, type ReactNode } from 'react';
import { api } from '@/api/client';

/**
 * One form for every create and edit in the console. Fields are described, not hand-built, so each record type's
 * form is a short list. Edits send only the fields that changed; creates send everything filled in.
 */

export type FieldKind = 'text' | 'textarea' | 'number' | 'money' | 'select' | 'multiselect' | 'switch' | 'date';

export interface Field {
  name: string;
  label: string;
  kind?: FieldKind;
  required?: boolean;
  /** For select: the choices, or the key of a list from /api/forms/choices (towns, organizationTypes, …). */
  options?: { value: string; label: string }[] | ChoiceList;
  description?: string;
  placeholder?: string;
}

export type ChoiceList = 'towns' | 'organizationTypes' | 'locationTypes' | 'serviceTypes' | 'inputTypes' | 'organizations' | 'districts' | 'inputs' | 'commodities';

type Values = Record<string, unknown>;

export function useChoices() {
  return useQuery({
    queryKey: ['forms', 'choices'],
    queryFn: () => api.get<Record<ChoiceList, { value: string; label: string }[]>>('/forms/choices'),
    staleTime: 30 * 60 * 1000,
  });
}

interface Props {
  title: string;
  fields: Field[];
  /** Current values (edit) or defaults (create). */
  initial?: Values;
  /** 'edit' sends PUT with the changed fields; 'create' sends POST with all filled-in fields. */
  mode: 'edit' | 'create';
  path: string;
  /** Called after a successful save with the platform's answer (new values, or { id } for a create). */
  onSaved?: (result: unknown) => void;
  /** The button that opens the dialog; defaults to "Edit" / "Add". */
  trigger?: (open: () => void) => ReactNode;
  submitLabel?: string;
}

export function FormDialog({ title, fields, initial = {}, mode, path, onSaved, trigger, submitLabel }: Props) {
  const [opened, setOpened] = useState(false);
  const [values, setValues] = useState<Values>(initial);
  const qc = useQueryClient();
  const choices = useChoices();
  useEffect(() => { if (opened) setValues(initial); }, [opened]); // eslint-disable-line react-hooks/exhaustive-deps

  const changed = useMemo(() => {
    const out: Values = {};
    for (const f of fields) {
      const now = values[f.name];
      const before = initial[f.name];
      if (mode === 'create') {
        if (now !== undefined && now !== null && now !== '' && !(Array.isArray(now) && now.length === 0)) out[f.name] = now;
      } else if (Array.isArray(now) || Array.isArray(before)) {
        const a = [...((now as string[]) ?? [])].sort().join(','), b = [...((before as string[]) ?? [])].sort().join(',');
        if (a !== b) out[f.name] = now ?? [];
      } else if (String(now ?? '') !== String(before ?? '')) {
        out[f.name] = now === '' ? null : now;
      }
    }
    return out;
  }, [values, initial, fields, mode]);

  const missing = fields.filter((f) => f.required && (values[f.name] === undefined || values[f.name] === null || values[f.name] === ''));

  const save = useMutation({
    mutationFn: () => (mode === 'edit' ? api.put(path, changed) : api.post(path, changed)),
    onSuccess: (result) => {
      qc.invalidateQueries();
      setOpened(false);
      onSaved?.(result);
    },
  });

  const set = (name: string, v: unknown) => setValues((prev) => ({ ...prev, [name]: v }));
  const open = () => { save.reset(); setOpened(true); };

  return (
    <>
      {trigger ? trigger(open) : (
        <Button size="compact-sm" variant="light" color="navy.8" onClick={open}
                leftSection={mode === 'edit' ? <IconPencil size={14} /> : <IconPlus size={14} />}>
          {mode === 'edit' ? 'Edit' : 'Add'}
        </Button>
      )}
      <Modal opened={opened} onClose={() => setOpened(false)} title={title} size="lg" centered>
        <form onSubmit={(e) => { e.preventDefault(); if (!missing.length) save.mutate(); }}
          onKeyDown={(e) => { if (e.key === 'Enter' && (e.target as HTMLElement).tagName === 'INPUT') e.preventDefault(); }}>
          <Stack gap="sm">
            {fields.map((f) => {
              const v = values[f.name];
              const common = { label: f.label, description: f.description, required: f.required, placeholder: f.placeholder };
              const opts = (Array.isArray(f.options) ? f.options : f.options ? choices.data?.[f.options] ?? [] : [])
                .map((o) => (/^[A-Z0-9_]+$/.test(o.label) ? { ...o, label: humanize(o.label) } : o));
              switch (f.kind) {
                case 'textarea':
                  return <Textarea key={f.name} {...common} autosize minRows={2} value={(v as string) ?? ''} onChange={(e) => set(f.name, e.currentTarget.value)} />;
                case 'number':
                case 'money':
                  return <NumberInput key={f.name} {...common} value={v === null || v === undefined || v === '' ? '' : Number(v)} decimalScale={f.kind === 'money' ? 2 : undefined}
                                      thousandSeparator="," prefix={f.kind === 'money' ? 'K' : undefined} onChange={(n) => set(f.name, n === '' ? '' : n)} />;
                case 'select':
                  return <Select key={f.name} {...common} data={opts} searchable clearable={!f.required} value={v === undefined || v === null ? null : String(v)}
                                 onChange={(x) => set(f.name, x ?? '')} nothingFoundMessage="No match" />;
                case 'date':
                  return <TextInput key={f.name} {...common} type="date" value={typeof v === 'string' ? v.slice(0, 10) : ''} onChange={(e) => set(f.name, e.currentTarget.value)} />;
                case 'multiselect':
                  return <MultiSelect key={f.name} {...common} data={opts} value={Array.isArray(v) ? (v as string[]) : []} onChange={(x) => set(f.name, x)} />;
                case 'switch':
                  return <Switch key={f.name} label={f.label} description={f.description} checked={!!v && v !== 'false'} onChange={(e) => set(f.name, e.currentTarget.checked)} />;
                default:
                  return <TextInput key={f.name} {...common} value={(v as string) ?? ''} onChange={(e) => set(f.name, e.currentTarget.value)} />;
              }
            })}
            {save.isError && <Alert color="red" variant="light">{(save.error as Error).message}</Alert>}
            <Group justify="flex-end" mt="xs">
              <Button variant="subtle" color="gray" onClick={() => setOpened(false)}>Cancel</Button>
              <Button type="submit" color="navy.8" loading={save.isPending}
                      disabled={missing.length > 0 || (mode === 'edit' && Object.keys(changed).length === 0)}>
                {submitLabel ?? (mode === 'edit' ? 'Save changes' : 'Create')}
              </Button>
            </Group>
          </Stack>
        </form>
      </Modal>
    </>
  );
}

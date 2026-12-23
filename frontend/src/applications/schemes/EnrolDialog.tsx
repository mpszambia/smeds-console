import { Alert, Badge, Button, Group, Modal, Paper, SimpleGrid, Stack, Text, TextInput } from '@mantine/core';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { IconSearch } from '@tabler/icons-react';
import { useState } from 'react';
import { api } from '@/api/client';
import { formatDate } from '@/lib/format';
import { genderLabel } from '@/applications/farmers/shared';

interface Candidate {
  farmerId: number; name: string; nrc?: string; gender?: string; phone?: string; town?: string; district?: string;
  registered?: string; active: boolean; verified: boolean; cards: number; onScheme: boolean; schemes: string[];
}

function Item({ label, value }: { label: string; value?: string | number | null }) {
  return (
    <div>
      <Text fz={11} fw={700} tt="uppercase" c="dimmed" style={{ letterSpacing: '0.05em' }}>{label}</Text>
      <Text fz={14} fw={500}>{value === undefined || value === null || value === '' ? '–' : value}</Text>
    </div>
  );
}

/** Enrol one beneficiary: find them by NRC, check who they are, then confirm. */
export function EnrolDialog({ schemeId, schemeName, onEnrolled }: { schemeId: number; schemeName?: string; onEnrolled: (name: string) => void }) {
  const qc = useQueryClient();
  const [open, setOpen] = useState(false);
  const [nrc, setNrc] = useState('');
  const [found, setFound] = useState<Candidate>();
  const [error, setError] = useState<string>();
  const [searching, setSearching] = useState(false);

  const reset = () => { setNrc(''); setFound(undefined); setError(undefined); };
  const close = () => { setOpen(false); reset(); };

  const search = async () => {
    if (!nrc.trim()) return;
    setSearching(true); setError(undefined); setFound(undefined);
    try {
      setFound(await api.get<Candidate>(`/schemes/${schemeId}/farmers/lookup?nrc=${encodeURIComponent(nrc.trim())}`));
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setSearching(false);
    }
  };

  const enrol = useMutation({
    mutationFn: () => api.post(`/schemes/${schemeId}/farmers`, { farmerId: found!.farmerId }),
    onSuccess: () => { qc.invalidateQueries(); onEnrolled(found!.name); close(); },
  });

  return (
    <>
      <Button size="compact-sm" color="navy.8" onClick={() => setOpen(true)}>Enrol beneficiary</Button>
      <Modal opened={open} onClose={close} title={<Text fw={700}>Enrol a beneficiary{schemeName ? ` on ${schemeName}` : ''}</Text>} size="lg">
        <Stack gap="md">
          <Group align="flex-end" gap={8}>
            <TextInput label="Beneficiary NRC" placeholder="123456/12/1" value={nrc} style={{ flex: 1 }} data-autofocus
                       onChange={(e) => { setNrc(e.currentTarget.value); setFound(undefined); setError(undefined); }}
                       onKeyDown={(e) => { if (e.key === 'Enter') search(); }} />
            <Button leftSection={<IconSearch size={15} />} onClick={search} loading={searching} disabled={!nrc.trim()} variant="default">Find</Button>
          </Group>

          {error && <Alert color="red" variant="light">{error}</Alert>}

          {found && (
            <Paper withBorder radius="md" p="md">
              <Group justify="space-between" mb="sm">
                <Text fw={700} fz={17}>{found.name || `Beneficiary ${found.farmerId}`}</Text>
                <Group gap={6}>
                  <Badge variant="light" color={found.verified ? 'green' : 'gray'}>{found.verified ? 'Verified' : 'Pre-registered'}</Badge>
                  {!found.active && <Badge variant="light" color="red">Inactive</Badge>}
                </Group>
              </Group>
              <SimpleGrid cols={3} spacing="sm" verticalSpacing="sm">
                <Item label="NRC" value={found.nrc} />
                <Item label="Gender" value={genderLabel(found.gender)} />
                <Item label="Phone" value={found.phone} />
                <Item label="Town" value={found.town} />
                <Item label="District" value={found.district} />
                <Item label="Registered" value={found.registered ? formatDate(found.registered) : undefined} />
                <Item label="Cards" value={found.cards} />
              </SimpleGrid>
              <Text fz={11} fw={700} tt="uppercase" c="dimmed" mt="sm" style={{ letterSpacing: '0.05em' }}>Current schemes</Text>
              <Text fz={14}>{found.schemes.length ? found.schemes.join(', ') : 'Not on any scheme yet'}</Text>
            </Paper>
          )}

          {found?.onScheme && <Alert color="blue" variant="light">{found.name} is already on {schemeName ?? 'this scheme'}.</Alert>}
          {enrol.isError && <Alert color="red" variant="light">{(enrol.error as Error).message}</Alert>}

          <Group justify="flex-end" gap={8}>
            <Button variant="default" onClick={close}>Cancel</Button>
            {found && !found.onScheme && (
              <Button color="smedsRed" loading={enrol.isPending} onClick={() => enrol.mutate()}>
                Confirm and enrol{schemeName ? ` on ${schemeName}` : ''}
              </Button>
            )}
          </Group>
        </Stack>
      </Modal>
    </>
  );
}

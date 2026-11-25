import { useCallback, useState } from 'react';
import { Linking, Platform, View } from 'react-native';
import * as ImagePicker from 'expo-image-picker';
import { router, useLocalSearchParams } from 'expo-router';
import { art, Button, Field, Label, MenuItem, Notice, Page, Photo, Result, RowView, styles, TextButton } from '../components/ui';
import { htmlText, imageUrl, item, key, record, rows, str } from '../lib/api';
import { useAction, useQuery } from '../lib/query';
import { useRana } from '../lib/state';
import { RequireAccount } from './auth';

async function attach() {
  const result = await ImagePicker.launchImageLibraryAsync({ mediaTypes: ['images'], quality: 0.75 });
  return result.canceled ? null : result.assets[0];
}

function ticketBody(fields: Record<string, string>, attachment: ImagePicker.ImagePickerAsset | null) {
  if (!attachment) return fields;
  const form = new FormData();
  for (const [name, value] of Object.entries(fields)) form.append(name, value);
  const safeName = (attachment.fileName ?? 'attachment.jpg').replace(/[^A-Za-z0-9._-]/g, '_');
  if (Platform.OS === 'web' && attachment.file) form.append('image', attachment.file, safeName);
  else form.append('image', { uri: attachment.uri, name: safeName, type: attachment.mimeType || 'image/jpeg' } as unknown as Blob);
  form.append('filename', safeName);
  return form;
}

function Attachments({ files }: { files: unknown }) {
  const { t } = useRana();
  return <RowView style={{ flexWrap: 'wrap' }}>
    {(Array.isArray(files) ? files : []).map((file, index) => {
      const url = imageUrl(typeof file === 'string' ? file : record(file).url);
      return url && <TextButton key={index} title={t('attachment') + ' ' + (index + 1)} onPress={() => {
        void Linking.openURL(url).catch(() => undefined);
      }} />;
    })}
  </RowView>;
}

function SupportContent() {
  const { call, t, revision } = useRana();
  const [page, setPage] = useState(1);
  const load = useCallback((signal: AbortSignal) => call('tickets', { signal, query: { page } }), [call, page]);
  const query = useQuery(load, {}, revision);
  const tickets = rows(item(query.data).tickets ?? query.data);
  const last = Number(record(query.data.meta).last_page) || 1;
  return <Page title={t('support')} refreshing={query.busy} reload={query.reload}>
    <Button title={t('new_ticket')} onPress={() => router.push('/ticket/new')} />
    <Result {...query} empty={!tickets.length ? t('no_tickets') : undefined}>
      {tickets.map(ticket => <View key={str(ticket.id)} style={styles.panel}>
        <MenuItem title={str(ticket.subject)} detail={'#' + str(ticket.code) + ' · ' + str(ticket.status)}
          onPress={() => router.push({ pathname: '/ticket/[id]', params: { id: str(ticket.id), subject: str(ticket.subject) } })} />
        <Label numberOfLines={2}>{htmlText(ticket.details)}</Label>
        <Attachments files={ticket.files} />
      </View>)}
      {last > 1 && <RowView style={{ justifyContent: 'space-between' }}>
        <TextButton title={t('previous')} disabled={page <= 1} onPress={() => setPage(page - 1)} />
        <Label>{page} / {last}</Label>
        <TextButton title={t('next')} disabled={page >= last} onPress={() => setPage(page + 1)} />
      </RowView>}
    </Result>
  </Page>;
}

export function Support() {
  return <RequireAccount><SupportContent /></RequireAccount>;
}

function TicketContent() {
  const { id, subject } = useLocalSearchParams<{ id: string; subject?: string }>();
  const { call, t, changed } = useRana();
  const creating = id === 'new';
  const [title, setTitle] = useState('');
  const [details, setDetails] = useState('');
  const [file, setFile] = useState<ImagePicker.ImagePickerAsset | null>(null);
  const action = useAction();
  const load = useCallback(async (signal: AbortSignal) => creating ? [] : rows(item(await call('tickets/' + key(id), { signal })).ticket_replies), [call, creating, id]);
  const query = useQuery(load, []);
  const submit = () => void action.run(async () => {
    if (!details.trim() || (creating && !title.trim())) throw Error('required_fields');
    if (creating) {
      const response = await call('tickets', { body: ticketBody({ subject: title.trim(), details: details.trim() }, file) });
      const ticket = record(item(response).ticket);
      if (!ticket.id) throw Error(str(response.message, 'request_failed'));
      changed();
      router.replace({ pathname: '/ticket/[id]', params: { id: str(ticket.id), subject: title.trim() } });
    } else {
      await call('tickets/reply', { body: ticketBody({ ticket_id: id, reply: details.trim() }, file) });
      query.reload();
    }
    setDetails('');
    setFile(null);
  });
  return <Page title={creating ? t('new_ticket') : subject || t('support')} refreshing={query.busy} reload={!creating ? query.reload : undefined}>
    {!creating && <Result {...query} empty={!query.data.length ? t('no_replies') : undefined}>
      {query.data.map((reply, index) => <View style={styles.panel} key={str(reply.id, String(index))}>
        <RowView>
          <Photo value={reply.image} fallback={art.person} style={{ width: 35, height: 35, borderRadius: 18 }} />
          <View style={styles.flex}><Label weight="bold">{str(reply.name)}</Label><Label style={styles.muted}>{str(reply.date)}</Label></View>
        </RowView>
        <Label>{htmlText(reply.reply)}</Label>
        <Attachments files={reply.files} />
      </View>)}
    </Result>}
    {creating && <Field label={t('subject')} value={title} onChangeText={setTitle} />}
    <Field label={t(creating ? 'details' : 'reply')} value={details} onChangeText={setDetails} multiline />
    <RowView>
      <TextButton title={t('add_attachment')} onPress={() => void action.run(async () => { setFile(await attach()); })} />
      {file && <TextButton title={(file.fileName || t('attachment')) + ' ×'} onPress={() => setFile(null)} />}
    </RowView>
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t('send')} onPress={submit} loading={action.busy} />
  </Page>;
}

export function Ticket() {
  return <RequireAccount><TicketContent /></RequireAccount>;
}

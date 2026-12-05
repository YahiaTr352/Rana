import { useCallback, useState } from 'react';
import { Linking, Platform, Pressable, StyleSheet, View } from 'react-native';
import * as ImagePicker from 'expo-image-picker';
import { router, useLocalSearchParams } from 'expo-router';
import { art, Button, colors, Field, Icon, Label, Notice, Page, Photo, Result, RowView, styles, TextButton } from '../components/ui';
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
  const [expanded, setExpanded] = useState<string>();
  const load = useCallback((signal: AbortSignal) => call('tickets', { signal, query: { page } }), [call, page]);
  const query = useQuery(load, {}, revision);
  const tickets = rows(item(query.data).tickets ?? query.data);
  const last = Number(record(query.data.meta ?? item(query.data).meta).last_page) || 1;
  return <Page title={t('support')} refreshing={query.busy} reload={query.reload}>
    <Pressable accessibilityRole="button" accessibilityLabel={t('new_ticket')} onPress={() => router.push('/ticket/new')}>
      <RowView style={support.addTicket}>
        <Icon name="add-circle" color={colors.muted} size={22} />
        <Label weight="medium">{t('new_ticket')}</Label>
      </RowView>
    </Pressable>
    <Result {...query} empty={!tickets.length ? t('no_tickets') : undefined}>
      {tickets.map(ticket => {
        const id = str(ticket.id);
        const subject = str(ticket.subject);
        const open = expanded === id;
        return <View key={id} style={support.ticket}>
          <Pressable accessibilityRole="button" accessibilityLabel={subject} accessibilityState={{ expanded: open }}
            onPress={() => setExpanded(open ? undefined : id)}>
            <RowView style={support.ticketHeader}>
              <View style={support.expandIcon}><Icon name={open ? 'chevron-up' : 'chevron-down'} size={16} color={colors.white} /></View>
              <Label style={styles.flex} numberOfLines={1} weight="medium">{subject}</Label>
              <Label style={support.status}>{str(ticket.status)}</Label>
            </RowView>
          </Pressable>
          {open && <View style={support.ticketBody}>
            <RowView>
              <Label weight="bold">{t('ticket_id')}</Label>
              <Label>#{str(ticket.code, id)}</Label>
            </RowView>
            <View style={support.separator} />
            <Label weight="bold">{t('details')}</Label>
            <Label>{htmlText(ticket.details)}</Label>
            <Attachments files={ticket.files} />
            <Button title={t('reply')} onPress={() => router.push({ pathname: '/ticket/[id]', params: { id, subject } })} />
          </View>}
        </View>;
      })}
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
  const { call, t, changed, session } = useRana();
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
      await call('tickets', { body: ticketBody({ subject: title.trim(), details: details.trim() }, file) });
      changed();
      router.dismissTo('/support');
    } else {
      await call('tickets/reply', { body: ticketBody({ ticket_id: id, reply: details.trim() }, file) });
      query.reload();
    }
    setDetails('');
    setFile(null);
  });
  return <Page title={creating ? t('new_ticket') : subject || t('support')} refreshing={query.busy} reload={!creating ? query.reload : undefined}>
    {!creating && <Result {...query} empty={!query.data.length ? t('no_replies') : undefined}>
      {query.data.map((reply, index) => {
        const sender = !!session && str(reply.user_id) === str(session.user.id);
        const date = str(reply.date);
        return <View key={str(reply.id, String(index))} style={support.message}>
          <RowView style={[support.messageRow, sender && support.sentRow]}>
            {!sender && <Photo value={reply.image} fallback={art.person} style={support.avatar} />}
            <View style={[support.bubble, sender ? support.sent : support.received]}>
              <Label style={sender && support.sentText}>{htmlText(reply.reply)}</Label>
              {Array.isArray(reply.files) && reply.files.length > 0 &&
                <View style={support.attachmentBox}><Attachments files={reply.files} /></View>}
            </View>
          </RowView>
          {!!date && date !== str(query.data[index + 1]?.date) && <Label style={styles.muted}>{date}</Label>}
        </View>;
      })}
    </Result>}
    {creating && <Field label={t('subject')} value={title} onChangeText={setTitle} />}
    <Field label={t(creating ? 'details' : 'reply')} value={details} onChangeText={setDetails} multiline />
    <RowView style={creating && support.filePicker}>
      <TextButton title={t('add_attachment')} onPress={() => void action.run(async () => { setFile(await attach()); })} />
      {file && <TextButton title={(file.fileName || t('attachment')) + ' ×'} onPress={() => setFile(null)} />}
    </RowView>
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t('send')} onPress={submit} loading={action.busy} disabled={!details.trim() || (creating && !title.trim())} />
  </Page>;
}

export function Ticket() {
  return <RequireAccount><TicketContent /></RequireAccount>;
}

const support = StyleSheet.create({
  addTicket: { minHeight: 55, borderWidth: 1, borderColor: colors.blueGray, borderRadius: 5, backgroundColor: colors.background, justifyContent: 'center' },
  ticket: { borderWidth: StyleSheet.hairlineWidth, borderColor: '#D8D8D8' },
  ticketHeader: { padding: 10, minHeight: 55 },
  expandIcon: { width: 24, height: 24, borderRadius: 12, backgroundColor: colors.gold, alignItems: 'center', justifyContent: 'center' },
  status: { fontSize: 11, textAlign: 'center', color: colors.white, backgroundColor: colors.red, paddingHorizontal: 12, paddingVertical: 3, borderRadius: 20 },
  ticketBody: { borderTopWidth: StyleSheet.hairlineWidth, borderColor: '#D8D8D8', padding: 15, gap: 8 },
  separator: { backgroundColor: '#D8D8D8', height: StyleSheet.hairlineWidth, marginVertical: 4 },
  message: { gap: 8 },
  messageRow: { alignItems: 'flex-end' },
  sentRow: { justifyContent: 'flex-end' },
  avatar: { width: 40, height: 40, borderRadius: 20 },
  bubble: { width: '78%', maxWidth: 220, padding: 10, gap: 6, borderRadius: 10 },
  sent: { backgroundColor: colors.gold, borderBottomEndRadius: 0 },
  received: { backgroundColor: colors.background, borderBottomStartRadius: 0 },
  sentText: { color: colors.white },
  attachmentBox: { backgroundColor: colors.white },
  filePicker: { borderWidth: 1, borderColor: colors.border, paddingHorizontal: 10, minHeight: 50 },
});

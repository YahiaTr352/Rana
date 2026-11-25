import { router } from 'expo-router';
import { Button, Notice, Page } from '../components/ui';
import { useRana } from '../lib/state';

export default function NotFound() {
  const { t } = useRana();
  return <Page title={t('not_found')}><Notice message={t('not_found')} />
    <Button title={t('Home')} onPress={() => router.replace('/home')} />
  </Page>;
}

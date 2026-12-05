import { useState } from 'react';
import { Platform, View } from 'react-native';
import * as Updates from 'expo-updates';
import { Button, Label, Notice, Page, styles } from '../components/ui';
import { useAction } from '../lib/query';
import { useRana } from '../lib/state';

function UpdateControls() {
  const { t } = useRana();
  const { isChecking, isDownloading, isStartupProcedureRunning, isUpdatePending } = Updates.useUpdates();
  const [downloadReady, setDownloadReady] = useState(false);
  const [upToDate, setUpToDate] = useState(false);
  const action = useAction();
  const ready = downloadReady || isUpdatePending;
  const checking = isChecking || isDownloading || isStartupProcedureRunning;

  const check = () => void action.run(async () => {
    setUpToDate(false);
    try {
      const update = await Updates.checkForUpdateAsync();
      if (!update.isAvailable && !update.isRollBackToEmbedded) {
        setUpToDate(true);
        return;
      }
      const download = await Updates.fetchUpdateAsync();
      if (!download.isNew && !download.isRollBackToEmbedded) throw new Error();
      setDownloadReady(true);
    } catch {
      throw new Error('ota_check_failed');
    }
  });

  const restart = () => void action.run(async () => {
    try {
      await Updates.reloadAsync();
    } catch {
      throw new Error('ota_restart_failed');
    }
  });

  return <>
    <View style={styles.panel}><Label>{t('ota_automatic')}</Label></View>
    {ready && <Notice message={t('ota_ready')} />}
    {upToDate && !ready && <Notice message={t('ota_up_to_date')} />}
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t(ready ? 'ota_restart' : 'ota_check')} loading={action.busy || checking}
      onPress={ready ? restart : check} />
  </>;
}

export default function AppUpdates() {
  const { t } = useRana();
  const supported = (Platform.OS === 'android' || Platform.OS === 'ios') && Updates.isEnabled;
  return <Page title={t('app_updates')}>
    {supported ? <UpdateControls /> : <Notice message={t('ota_unavailable')} />}
  </Page>;
}

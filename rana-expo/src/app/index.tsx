import { Redirect } from 'expo-router';
import { useRana } from '../lib/state';

export default function Index() {
  const { session, guest, ready } = useRana();
  if (!ready) return null;
  return <Redirect href={session || guest ? '/home' : '/login'} />;
}

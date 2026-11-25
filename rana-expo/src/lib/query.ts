import { useCallback, useEffect, useRef, useState } from 'react';
import { useRana } from './state';

export function useQuery<T>(load: (signal: AbortSignal) => Promise<T>, initial: T, revision = 0) {
  const [data, setData] = useState(initial);
  const [refresh, setRefresh] = useState(0);
  const { errorText } = useRana();
  const [completion, setCompletion] = useState<{
    load: typeof load; refresh: number; revision: number; errorText: typeof errorText; error: string;
  }>();
  const reload = useCallback(() => setRefresh(current => current + 1), []);

  useEffect(() => {
    const controller = new AbortController();
    const request = { load, refresh, revision, errorText };
    load(controller.signal).then(value => {
      if (controller.signal.aborted) return;
      setData(value);
      setCompletion({ ...request, error: '' });
    }).catch(cause => {
      if (!controller.signal.aborted) setCompletion({ ...request, error: errorText(cause) });
    });
    return () => controller.abort();
  }, [load, refresh, errorText, revision]);
  const current = completion?.load === load && completion.refresh === refresh &&
    completion.revision === revision && completion.errorText === errorText;
  return { data, busy: !current, error: current ? completion.error : '', reload };
}

export function useAction() {
  const lock = useRef(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const { errorText } = useRana();
  const run = async (task: () => Promise<void>) => {
    if (lock.current) return;
    lock.current = true;
    setBusy(true);
    setError('');
    try {
      await task();
    } catch (cause) {
      setError(errorText(cause));
    } finally {
      lock.current = false;
      setBusy(false);
    }
  };
  return { busy, error, run, setError };
}

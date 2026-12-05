import { useCallback, useEffect, useRef, useState } from 'react';
import type { LayoutChangeEvent, ScrollViewProps } from 'react-native';
import { record, type Row, rows, str } from './api';
import { useQuery } from './query';
import { useRana } from './state';

const getRows = (data: Row) => rows(data);

export function useScrollPages(
  request: (page: number, signal: AbortSignal) => Promise<Row>,
  revision = 0,
  readRows: (data: Row) => Row[] = getRows,
) {
  const { errorText } = useRana();
  const first = useCallback((signal: AbortSignal) => request(1, signal), [request]);
  const query = useQuery(first, {}, revision);
  const [more, setMore] = useState<{ base: Row; page: number; rows: Row[]; last: number }>();
  const [loading, setLoading] = useState<Row>();
  const [failure, setFailure] = useState<{ base: Row; message: string }>();
  const pending = useRef<AbortController | null>(null);
  const requested = useRef<{ base: Row; page: number } | null>(null);
  const metrics = useRef({ offset: 0, content: 0, viewport: 0 });
  const current = more?.base === query.data ? more : undefined;
  const meta = record(query.data.meta ?? record(query.data.data).meta);
  const page = current?.page ?? 1;
  const last = current?.last ?? (Number(meta.last_page) || 1);
  const error = failure?.base === query.data ? failure.message : '';
  const items = [...new Map([...readRows(query.data), ...(current?.rows ?? [])]
    .map((row, index) => [str(row.id ?? row.slug, 'row-' + index), row])).values()];

  const abort = useCallback(() => {
    pending.current?.abort();
    pending.current = null;
    requested.current = null;
  }, []);
  useEffect(() => abort, [abort, request, revision]);

  const loadNext = useCallback(async (retry = false) => {
    if (query.busy || query.error || page >= last || pending.current) return;
    const base = query.data;
    const next = page + 1;
    if (!retry && requested.current?.base === base && requested.current.page === next) return;
    const controller = new AbortController();
    pending.current = controller;
    requested.current = { base, page: next };
    setLoading(base);
    setFailure(undefined);
    try {
      const data = await request(next, controller.signal);
      if (controller.signal.aborted) return;
      const nextMeta = record(data.meta ?? record(data.data).meta);
      setMore({ base, page: next, rows: [...(current?.rows ?? []), ...readRows(data)], last: Number(nextMeta.last_page) || last });
    } catch (cause) {
      if (!controller.signal.aborted) setFailure({ base, message: errorText(cause) });
    } finally {
      if (pending.current === controller) {
        pending.current = null;
        setLoading(undefined);
      }
    }
  }, [current, errorText, last, page, query.busy, query.data, query.error, readRows, request]);

  const checkEnd = useCallback(() => {
    const { content, offset, viewport } = metrics.current;
    if (!error && viewport > 0 && content > 0 && content - viewport - offset < 280) void loadNext();
  }, [error, loadNext]);

  useEffect(() => {
    const frame = requestAnimationFrame(checkEnd);
    return () => cancelAnimationFrame(frame);
  }, [checkEnd]);

  const onScroll: ScrollViewProps['onScroll'] = ({ nativeEvent }) => {
    metrics.current.offset = Math.max(0, nativeEvent.contentOffset.y);
    metrics.current.viewport = nativeEvent.layoutMeasurement.height;
    metrics.current.content = nativeEvent.contentSize.height;
    checkEnd();
  };
  const onLayout = ({ nativeEvent }: LayoutChangeEvent) => {
    metrics.current.viewport = nativeEvent.layout.height;
    checkEnd();
  };
  const onContentSizeChange = (_width: number, height: number) => {
    metrics.current.content = height;
    checkEnd();
  };
  const reload = () => {
    abort();
    setMore(undefined);
    setFailure(undefined);
    setLoading(undefined);
    query.reload();
  };

  return {
    ...query, reload, items, meta, scrollEvents: { onScroll, onLayout, onContentSizeChange },
    next: { busy: !query.busy && loading === query.data, error: query.busy || query.error ? '' : error, retry: () => { void loadNext(true); } },
  };
}

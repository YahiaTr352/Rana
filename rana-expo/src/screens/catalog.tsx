import { type ComponentRef, useCallback, useEffect, useRef, useState } from 'react';
import { Modal, Platform, Pressable, RefreshControl, ScrollView, Share, StyleSheet, View, useWindowDimensions } from 'react-native';
import { Image } from 'expo-image';
import { router, useLocalSearchParams } from 'expo-router';
import { art, Button, Choice, colors, Field, IconButton, Label, Notice, Page, Photo, Result, RowView, Section, styles, TextButton } from '../components/ui';
import { htmlText, item, key, record, type Row, rows, str } from '../lib/api';
import { useAction, useQuery } from '../lib/query';
import { useRana } from '../lib/state';

const sections = [
  { key: 'best', title: 'best_sellers', path: 'products/best-seller' },
  { key: 'featured', title: 'featured_products', path: 'products/featured' },
  { key: 'latest', title: 'new_products', path: 'products/new-arrived' },
];

const productKey = (product: Row) => str(product.id) || str(product.slug);
const showProduct = (product: Row) => {
  const id = productKey(product);
  if (id) router.push({ pathname: '/product/[id]', params: { id } });
};

export function ProductCard({ product, narrow = false }: { product: Row; narrow?: boolean }) {
  const { t, currencyText } = useRana();
  const name = str(product.name, t('product'));
  if (narrow) return <Pressable accessibilityRole="button" accessibilityLabel={name} style={catalog.narrow} onPress={() => showProduct(product)}>
    <Photo value={product.thumbnail_image ?? product.image} style={catalog.narrowImage} fit="fill" catalogMedia />
    <View style={catalog.narrowTitle}><Label numberOfLines={1} weight="bold" style={catalog.narrowLabel}>{name}</Label></View>
  </Pressable>;
  return <Pressable accessibilityRole="button" accessibilityLabel={name} style={catalog.product} onPress={() => showProduct(product)}>
    <View>
      <Photo value={product.thumbnail_image ?? product.image} style={catalog.productImage} catalogMedia />
      {product.has_discount === true && !!str(product.discount) &&
        <View style={catalog.discount}><Label style={{ color: colors.white, fontSize: 11 }}>{str(product.discount)}</Label></View>}
    </View>
    <View style={catalog.productText}>
      {!!str(product.category) && <Label numberOfLines={1} style={catalog.categoryLabel}>{str(product.category)}</Label>}
      <Label numberOfLines={2} weight="bold" style={catalog.center}>{name}</Label>
      <RowView style={{ flexWrap: 'wrap', columnGap: 6, justifyContent: 'center' }}>
        <Label weight="bold" style={{ color: colors.gold }}>{currencyText(product.main_price ?? product.price, true)}</Label>
        {product.has_discount === true && <Label style={[styles.muted, catalog.slash]}>{currencyText(product.stroked_price, true)}</Label>}
      </RowView>
    </View>
  </Pressable>;
}

function ProductGrid({ products }: { products: Row[] }) {
  return <RowView style={catalog.grid}>
    {products.map(product => <ProductCard key={productKey(product)} product={product} />)}
  </RowView>;
}

function Horizontal({ children }: { children: React.ReactNode }) {
  const { rtl } = useRana();
  return <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={[catalog.horizontal, rtl && { flexDirection: 'row-reverse' }]}>{children}</ScrollView>;
}

function CategoryTile({ entry, small = false, onPress }: { entry: Row; small?: boolean; onPress?: () => void }) {
  const title = str(entry.name ?? entry.title);
  return <Pressable accessibilityRole="button" accessibilityLabel={title} style={small ? catalog.circleTile : catalog.tile} onPress={onPress}>
    <Photo value={entry.banner ?? entry.icon ?? entry.logo ?? entry.image ?? entry.photo ?? entry.avatar} style={small ? catalog.circle : catalog.tileImage} fit={small ? 'cover' : 'contain'} catalogMedia />
    <Label numberOfLines={2} style={catalog.center} weight="medium">{title}</Label>
  </Pressable>;
}

function sliders(value: Row): Row[] {
  return rows(value).map(row => ({ ...row, photo: row.photo ?? row.image ?? row.image_url }));
}

function Carousel({ images }: { images: Row[] }) {
  const window = useWindowDimensions();
  const width = Math.min(window.width, 600) - 40;
  const [active, setActive] = useState(0);
  const slider = useRef<ComponentRef<typeof ScrollView>>(null);
  const activeIndex = useRef(0);
  const { t } = useRana();
  useEffect(() => {
    if (images.length < 2) return;
    const timer = setInterval(() => {
      const next = (activeIndex.current + 1) % images.length;
      slider.current?.scrollTo({ x: next * width, animated: true });
    }, 3500);
    return () => clearInterval(timer);
  }, [images.length, width]);
  if (!images.length) return null;
  return <View style={catalog.carousel}>
    <ScrollView ref={slider} horizontal pagingEnabled snapToInterval={width} showsHorizontalScrollIndicator={false} scrollEventThrottle={80}
      onScroll={event => {
        const index = Math.round(event.nativeEvent.contentOffset.x / width);
        activeIndex.current = index;
        setActive(index);
      }}>
      {images.map((entry, index) => {
        const link = str(entry.link ?? entry.url);
        return <Pressable key={index} disabled={!link.includes('/product/')} accessibilityLabel={t('promotion') + ' ' + (index + 1)}
          onPress={() => router.push({ pathname: '/product/[id]', params: { id: link.split('/product/')[1].split(/[?#/]/)[0] } })}>
          <Photo value={entry.photo} fallback={art.banner} style={{ width, height: Math.max(122, width * 0.34), borderRadius: 12 }} catalogMedia />
        </Pressable>;
      })}
    </ScrollView>
    {images.length > 1 && <View style={catalog.dots}>{images.map((_, index) =>
      <View key={index} style={[catalog.dot, index === active && { backgroundColor: colors.gold }]} />)}</View>}
  </View>;
}

export function Home() {
  const { call, t } = useRana();
  const load = useCallback(async (signal: AbortSignal) => {
    const paths = ['sliders', 'categories', ...sections.map(section => section.path)];
    const responses = await Promise.allSettled(paths.map(path => call(path, { signal })));
    if (responses.every(response => response.status === 'rejected')) {
      const first = responses[0];
      if (first.status === 'rejected') throw first.reason;
    }
    return responses.map(response => response.status === 'fulfilled' ? response.value : null);
  }, [call]);
  const query = useQuery<RowValue[]>(load, []);
  const [sliderData, categories, ...products] = query.data;
  return <View style={styles.page}>
    <RowView style={catalog.header}>
      <Image source={art.logo} style={{ width: 55, height: 55 }} contentFit="contain" />
      <Label style={styles.flex} weight="bold">{t('welcome')}</Label>
      <IconButton name="grid-outline" label={t('menu')} onPress={() => router.push('/menu')} />
      <IconButton name="notifications-outline" label={t('notifications')} onPress={() => router.push('/notifications')} />
    </RowView>
    <ScrollView contentContainerStyle={styles.body} refreshControl={<RefreshControl refreshing={query.busy} onRefresh={query.reload} />}>
      <Result {...query}>
        <Carousel images={sliderData ? sliders(sliderData) : []} />
        <Section title={t('categories')} action={() => router.push('/categories')}>
          {categories ? <Horizontal>{rows(categories).map(entry => <CategoryTile key={str(entry.id)} entry={entry} small
            onPress={() => router.push({ pathname: '/products', params: { category: str(entry.id), title: str(entry.name) } })} />)}</Horizontal> :
            <Notice message={t('request_failed')} retry={query.reload} error />}
        </Section>
        {sections.map((section, index) => <Section key={section.key} title={t(section.title)} action={section.key === 'latest' ? () => router.push('/products') : undefined}>
          {products[index] ? section.key === 'latest' ? <ProductGrid products={rows(products[index])} /> :
            <Horizontal>{rows(products[index]).map(product => <ProductCard key={productKey(product)} product={product} narrow />)}</Horizontal> :
            <Notice message={t('request_failed')} retry={query.reload} error />}
        </Section>)}
      </Result>
    </ScrollView>
  </View>;
}
type RowValue = Row | null;

type Filters = { category_id: string; brand_id: string; rate: string; price_from: string; price_to: string };
const blankFilters: Filters = { category_id: '', brand_id: '', rate: '', price_from: '', price_to: '' };

export function Products() {
  const params = useLocalSearchParams<{ category?: string; brand?: string; title?: string; feed?: string; flash?: string; related?: string; search?: string }>();
  const { call, t } = useRana();
  const [input, setInput] = useState(params.search ?? '');
  const [search, setSearch] = useState(params.search ?? '');
  const [sort, setSort] = useState('DESC');
  const initial = { ...blankFilters, category_id: params.category ?? '', brand_id: params.brand ?? '' };
  const [filters, setFilters] = useState(initial);
  const [draft, setDraft] = useState(filters);
  const [showFilters, setShowFilters] = useState(false);
  const [page, setPage] = useState(1);
  const feed = sections.find(section => section.key === params.feed);
  const filtered = search || Object.values(filters).some(Boolean) || sort !== 'DESC' || params.flash || params.related;
  const load = useCallback((signal: AbortSignal) => call(!filtered && feed ? feed.path : 'filter-products', {
    signal, query: { page, search, sort, ...filters, flash_id: params.flash, related_product_id: params.related },
  }), [call, feed, filtered, filters, page, params.flash, params.related, search, sort]);
  const query = useQuery(load, {});
  const categoryPath = params.category ? 'sub-categories/' + key(params.category) : 'categories';
  const loadOptions = useCallback(async (signal: AbortSignal) => {
    if (!showFilters) return { categories: [], brands: [] };
    const [categories, brands] = await Promise.all([call(categoryPath, { signal }), call('brands', { signal })]);
    return { categories: rows(categories), brands: rows(brands) };
  }, [call, categoryPath, showFilters]);
  const options = useQuery(loadOptions, { categories: [], brands: [] });
  const products = rows(query.data);
  const meta = record(query.data.meta);
  const submit = () => { setSearch(input.trim()); setPage(1); };
  const title = params.title || t(feed?.title ?? 'products');
  return <Page title={title} refreshing={query.busy} reload={query.reload}>
    <RowView>
      <View style={styles.flex}><Field label={t('search_products')} placeholder={t('search_products')} value={input} onChangeText={setInput} returnKeyType="search" onSubmitEditing={submit} /></View>
      <IconButton name="search-outline" label={t('Search')} onPress={submit} />
      <IconButton name="options-outline" label={t('filter')} onPress={() => { setDraft(filters); setShowFilters(true); }} />
    </RowView>
    <RowView style={{ justifyContent: 'space-between' }}>
      <Label>{t('result')} {str(meta.total, String(products.length))}</Label>
      <TextButton title={t(sort === 'DESC' ? 'newest_first' : 'oldest_first')} onPress={() => { setSort(sort === 'DESC' ? 'ASC' : 'DESC'); setPage(1); }} />
    </RowView>
    <Result {...query} empty={!products.length ? t('no_products') : undefined}><ProductGrid products={products} /></Result>
    {!query.busy && !query.error && !!Number(meta.last_page) && <RowView style={{ justifyContent: 'space-between' }}>
      <TextButton title={t('previous')} disabled={page === 1} onPress={() => setPage(page - 1)} />
      <Label>{page} / {str(meta.last_page)}</Label>
      <TextButton title={t('next')} disabled={page >= Number(meta.last_page)} onPress={() => setPage(page + 1)} />
    </RowView>}
    <Modal visible={showFilters} transparent animationType="slide" onRequestClose={() => setShowFilters(false)}>
      <View style={catalog.overlay}><ScrollView style={catalog.sheet} contentContainerStyle={{ padding: 20, gap: 10 }}>
        <RowView style={{ justifyContent: 'space-between' }}>
          <Label weight="bold">{t('filter')}</Label>
          <IconButton name="close-outline" label={t('close')} onPress={() => setShowFilters(false)} />
        </RowView>
        <Result {...options}>
          <Section title={t('categories')}><Horizontal>
            {(params.category ? [{ id: params.category, name: params.title || t('all') }, ...options.data.categories] :
              [{ id: '', name: t('all') }, ...options.data.categories]).map(entry =>
              <Choice key={str(entry.id)} label={str(entry.name)} active={draft.category_id === str(entry.id)} onPress={() => setDraft({ ...draft, category_id: str(entry.id) })} />)}
          </Horizontal></Section>
          {!params.brand && <Section title={t('brands')}><Horizontal>
            {[{ id: '', name: t('all') }, ...options.data.brands].map(entry =>
              <Choice key={str(entry.id)} label={str(entry.name)} active={draft.brand_id === str(entry.id)} onPress={() => setDraft({ ...draft, brand_id: str(entry.id) })} />)}
          </Horizontal></Section>}
        </Result>
        <RowView><View style={styles.flex}><Field label={t('price_from')} keyboardType="decimal-pad" value={draft.price_from} onChangeText={price_from => setDraft({ ...draft, price_from })} /></View>
          <View style={styles.flex}><Field label={t('price_to')} keyboardType="decimal-pad" value={draft.price_to} onChangeText={price_to => setDraft({ ...draft, price_to })} /></View></RowView>
        <Section title={t('rating')}><Horizontal>{['', '1', '2', '3', '4', '5'].map(rate =>
          <Choice key={rate} label={rate ? rate + ' ★' : t('all')} active={draft.rate === rate} onPress={() => setDraft({ ...draft, rate })} />)}</Horizontal></Section>
        <Button title={t('apply')} onPress={() => { setFilters(draft); setPage(1); setShowFilters(false); }} />
        <Button title={t('clear_filters')} outline onPress={() => { setDraft(initial); setFilters(initial); setPage(1); setShowFilters(false); }} />
      </ScrollView></View>
    </Modal>
  </Page>;
}

type Collection = 'categories' | 'brands' | 'stars';

export function Collections({ type }: { type: Collection }) {
  const { call, t } = useRana();
  const load = useCallback(async (signal: AbortSignal) => rows(await call(type === 'stars' ? 'celebrities' : type, { signal })), [call, type]);
  const query = useQuery(load, []);
  const open = (entry: Row) => {
    const id = str(entry.id);
    const title = str(entry.name);
    if (type === 'stars') router.push({ pathname: '/star/[id]', params: { id } });
    else if (type === 'brands') router.push({ pathname: '/products', params: { brand: id, title } });
    else router.push({ pathname: '/products', params: { category: id, title } });
  };
  return <Page title={t(type)} refreshing={query.busy} reload={query.reload}>
    {type === 'brands' && <Photo fallback={art.brand} style={catalog.banner} />}
    <Result {...query} empty={!query.data.length ? t('empty_list') : undefined}>
      <RowView style={catalog.grid}>{query.data.map(entry => <CategoryTile key={str(entry.id)} entry={entry} onPress={() => open(entry)} />)}</RowView>
    </Result>
  </Page>;
}

export function Star() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { call, t } = useRana();
  const load = useCallback(async (signal: AbortSignal) => item(await call('celebrities/' + key(id), { signal })), [call, id]);
  const query = useQuery(load, {});
  const star = query.data;
  return <Page title={str(star.name, t('stars'))}>
    <Result {...query}>
      <Photo value={star.image ?? star.photo} fallback={art.person} style={catalog.banner} fit="contain" catalogMedia />
      <Label weight="bold">{str(star.name)}</Label>
      <Label>{htmlText(star.description ?? star.bio)}</Label>
      <ProductGrid products={rows(star.products ?? star.items)} />
    </Result>
  </Page>;
}

function Countdown({ time }: { time: unknown }) {
  const [now, setNow] = useState(() => Date.now());
  useEffect(() => {
    const timer = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(timer);
  }, []);
  const date = Number(time) ? Number(time) * 1000 : Date.parse(str(time));
  const seconds = Math.max(0, Math.floor((date - now) / 1000) || 0);
  const parts = [Math.floor(seconds / 86400), Math.floor(seconds / 3600) % 24, Math.floor(seconds / 60) % 60, seconds % 60];
  return <Label weight="bold" style={catalog.center}>{parts.map(part => String(part).padStart(2, '0')).join(' : ')}</Label>;
}

export function FlashDeals() {
  const { t, call } = useRana();
  const load = useCallback(async (signal: AbortSignal) => rows(await call('flash-deals', { signal })), [call]);
  const query = useQuery(load, []);
  return <View style={styles.page}><ScrollView contentContainerStyle={styles.body} refreshControl={<RefreshControl refreshing={query.busy} onRefresh={query.reload} />}>
    <Label weight="bold" style={catalog.screenTitle}>{t('Flash Deal')}</Label>
    <Photo fallback={art.flash} style={catalog.banner} />
    <Result {...query} empty={!query.data.length ? t('no_deals') : undefined}>
      {query.data.map(deal => <Pressable accessibilityRole="button" key={str(deal.id)} style={styles.panel}
        onPress={() => router.push({ pathname: '/products', params: { flash: str(deal.id), title: str(deal.title) } })}>
        <Photo value={deal.banner} fallback={art.flash} style={catalog.banner} catalogMedia />
        <Label weight="bold">{str(deal.title)}</Label><Countdown time={deal.date} />
      </Pressable>)}
    </Result>
  </ScrollView></View>;
}

function ProductContent({ product }: { product: Row }) {
  const { call, t, session, changed, currencyText } = useRana();
  const id = productKey(product);
  const photos = rows(product.photos);
  const options = rows(product.choice_options);
  const productColors = rows(product.colors);
  const [selected, setSelected] = useState(options.map(option => str(Array.isArray(option.options) ? option.options[0] : '')));
  const [selectedColor, setColor] = useState(str(productColors[0]?.name));
  const [activePhoto, setPhoto] = useState<number>();
  const [quantity, setQuantity] = useState(1);
  const [notice, setNotice] = useState('');
  const action = useAction();
  const load = useCallback(async (signal: AbortSignal) => {
    const [related, wishlist, rating] = await Promise.allSettled([
      call('products/related/' + key(id), { signal }),
      session ? call('wishlists-check-product', { signal, query: { product_id: id } }) : Promise.resolve({}),
      call('product/rate/' + key(id), { signal }),
    ]);
    return {
      related: related.status === 'fulfilled' ? rows(related.value) : [],
      wishlist: wishlist.status === 'fulfilled' ? item(wishlist.value) : {},
      rating: rating.status === 'fulfilled' ? item(rating.value) : {},
    };
  }, [call, id, session]);
  const query = useQuery(load, { related: [], wishlist: {}, rating: {} } as { related: Row[]; wishlist: Row; rating: Row });
  const wishlisted = Boolean(query.data.wishlist.is_in_wishlist ?? query.data.wishlist.isWishlisted ?? query.data.wishlist.is_in_wish_list);
  const variant = [selectedColor, ...selected].filter(Boolean).join('-');
  const variation = rows(product.variants).find(entry => str(entry.variant ?? entry.name) === variant);
  const price = variation?.price !== undefined && !product.has_discount ? currencyText(variation.price) : currencyText(product.main_price, true);
  const amount = Number(variation?.qty ?? variation?.quantity ?? variation?.stock ?? product.current_stock);
  const available = !Number.isFinite(amount) || amount > 0;
  const photo = photos[activePhoto ?? -1]?.path ?? photos.find(photo => variant && photo.variant === variant)?.path ??
    photos.find(photo => selectedColor && str(photo.variant).startsWith(selectedColor))?.path ?? photos[0]?.path ?? product.thumbnail_image;
  const add = (buy = false) => {
    if (!session) { router.push('/login'); return; }
    void action.run(async () => {
      await call('carts/add', { body: { user_id: session.user.id, id: product.id, quantity, variant } });
      changed();
      setNotice(t('added_to_cart'));
      if (buy) router.navigate('/cart');
    });
  };
  const toggleWish = () => {
    if (!session) { router.push('/login'); return; }
    void action.run(async () => {
      await call(wishlisted ? 'wishlists-remove-product' : 'wishlists-add-product', { query: { user_id: str(session.user.id), product_id: id } });
      query.reload();
      changed();
    });
  };
  const share = async () => {
    const url = 'https://ranasecret.com/product/' + key(product.slug ?? id);
    if (Platform.OS === 'web' && !globalThis.navigator?.share) {
      try {
        await globalThis.navigator.clipboard.writeText(url);
        setNotice(t('link_copied'));
      } catch {
        setNotice(url);
      }
    } else if (Platform.OS === 'web') await globalThis.navigator.share({ title: str(product.name), url });
    else await Share.share({ message: str(product.name) + '\n' + url });
  };
  return <>
    <Photo value={photo} style={catalog.hero} catalogMedia />
    {photos.length > 1 && <Horizontal>{photos.map((picture, index) => <Pressable key={index} accessibilityRole="button" accessibilityLabel={t('product') + ' ' + (index + 1)} onPress={() => setPhoto(index)}>
      <Photo value={picture.path} style={catalog.thumb} catalogMedia />
    </Pressable>)}</Horizontal>}
    <RowView>
      <Label weight="bold" style={[styles.flex, catalog.screenTitle]}>{str(product.name)}</Label>
      <IconButton name={wishlisted ? 'heart' : 'heart-outline'} color={colors.gold} label={t('favorite')} onPress={toggleWish} />
      <IconButton name="share-social-outline" label={t('share')} onPress={() => { void share().catch(() => undefined); }} />
    </RowView>
    <RowView>
      <Label weight="bold" style={catalog.price}>{price}</Label>
      {product.has_discount === true && <Label style={catalog.slash}>{currencyText(product.stroked_price, true)}</Label>}
    </RowView>
    <TextButton title={'★ ' + str(query.data.rating.rating ?? product.rating, '0') + ' (' + str(product.rating_count, '0') + ') ' + t('reviews')}
      onPress={() => router.push({ pathname: '/reviews/[id]', params: { id } })} />
    {!!productColors.length && <Section title={t('color')}><Horizontal>
      {productColors.map(color => <Choice key={str(color.name)} active={selectedColor === color.name} label={str(color.name)} onPress={() => { setColor(str(color.name)); setPhoto(undefined); setQuantity(1); }} />)}
    </Horizontal></Section>}
    {options.map((option, index) => <Section key={str(option.name, String(index))} title={str(option.title)}>
      <Horizontal>{(Array.isArray(option.options) ? option.options : []).map(value => <Choice key={str(value)} active={selected[index] === str(value)} label={str(value)} onPress={() => {
        setSelected(previous => previous.map((current, i) => i === index ? str(value) : current)); setPhoto(undefined); setQuantity(1);
      }} />)}</Horizontal>
    </Section>)}
    <RowView><Label style={styles.flex}>{t(available ? 'quantity' : 'sold_out')}</Label>
      <IconButton name="remove-circle-outline" label={t('less')} onPress={() => setQuantity(Math.max(1, quantity - 1))} />
      <Label weight="bold">{quantity}</Label>
      <IconButton name="add-circle-outline" label={t('more')} onPress={() => {
        if (available && (!Number.isFinite(amount) || quantity < amount)) setQuantity(quantity + 1);
      }} />
    </RowView>
    {!!notice && <Notice message={notice} />}
    {!!action.error && <Notice message={action.error} error />}
    <RowView><Button style={styles.flex} title={t('add_to_cart')} loading={action.busy} disabled={!available} onPress={() => add()} />
      <Button style={styles.flex} title={t('buy_now')} outline disabled={!available || action.busy} onPress={() => add(true)} /></RowView>
    <Section title={t('description')}><Label>{htmlText(product.description)}</Label></Section>
    {!!query.data.related.length && <Section title={t('related_products')} action={() => router.push({ pathname: '/products', params: { related: id, title: t('related_products') } })}>
      <Horizontal>{query.data.related.map(entry => <ProductCard key={productKey(entry)} product={entry} narrow />)}</Horizontal>
    </Section>}
  </>;
}

export function Product() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { call, t } = useRana();
  const load = useCallback(async (signal: AbortSignal) => item(await call('products/' + key(id), { signal })), [call, id]);
  const query = useQuery(load, {});
  return <Page title={str(query.data.name, t('product'))} refreshing={query.busy} reload={query.reload}>
    <Result {...query} empty={!query.data.id ? t('no_products') : undefined}>
      <ProductContent key={productKey(query.data)} product={query.data} />
    </Result>
  </Page>;
}

export function Reviews() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { call, t, session } = useRana();
  const load = useCallback(async (signal: AbortSignal) => rows(await call('reviews/product/' + key(id), { signal })), [call, id]);
  const query = useQuery(load, []);
  const [rate, setRate] = useState(5);
  const [comment, setComment] = useState('');
  const [notice, setNotice] = useState('');
  const action = useAction();
  const submit = () => void action.run(async () => {
    if (!comment.trim()) throw Error('required_fields');
    await call('reviews/submit', { body: { product_id: id, user_id: session?.user.id, rating: rate, comment: comment.trim() } });
    setComment('');
    setNotice(t('review_sent'));
    query.reload();
  });
  return <Page title={t('reviews')} refreshing={query.busy} reload={query.reload}>
    <Result {...query} empty={!query.data.length ? t('no_reviews') : undefined}>
      {query.data.map((entry, index) => <View key={str(entry.id, String(index))} style={styles.panel}>
        <Label weight="bold">{str(entry.user_name ?? entry.name)}</Label>
        <Label style={{ color: colors.gold }}>{'★'.repeat(Math.max(0, Math.min(5, Number(entry.rating) || 0)))}</Label>
        <Label>{htmlText(entry.comment)}</Label>
      </View>)}
    </Result>
    {session && <Section title={t('add_review')}>
      <RowView>{[1, 2, 3, 4, 5].map(value => <IconButton key={value} name={value <= rate ? 'star' : 'star-outline'}
        color={colors.gold} label={String(value)} onPress={() => setRate(value)} />)}</RowView>
      <Field label={t('comment')} multiline value={comment} onChangeText={setComment} />
      {!!notice && <Notice message={notice} />}
      {!!action.error && <Notice message={action.error} error />}
      <Button title={t('send')} onPress={submit} loading={action.busy} />
    </Section>}
  </Page>;
}

const catalog = StyleSheet.create({
  header: { paddingHorizontal: 15, marginTop: 10, marginBottom: 9 },
  carousel: { gap: 7 },
  dots: { flexDirection: 'row', gap: 5, alignSelf: 'center' },
  dot: { width: 6, height: 6, borderRadius: 3, backgroundColor: colors.border },
  horizontal: { gap: 10, paddingVertical: 3 },
  grid: { flexWrap: 'wrap', justifyContent: 'space-between', alignItems: 'flex-start', rowGap: 12 },
  product: { width: '48%', backgroundColor: colors.white, overflow: 'hidden' },
  narrow: { width: 115, height: 165, overflow: 'hidden' },
  narrowImage: { width: '100%', height: '100%' },
  narrowTitle: { position: 'absolute', bottom: 0, width: '100%', height: 35, justifyContent: 'center', backgroundColor: '#0006', paddingHorizontal: 8 },
  narrowLabel: { textAlign: 'center', color: colors.white, fontSize: 11 },
  productImage: { width: '100%', aspectRatio: 0.82, backgroundColor: colors.background },
  productText: { gap: 2, padding: 8 },
  discount: { position: 'absolute', top: 8, left: 8, backgroundColor: colors.gold, paddingHorizontal: 5, borderRadius: 4 },
  slash: { textDecorationLine: 'line-through', color: colors.subtle },
  circleTile: { width: 90, gap: 6, alignItems: 'center' },
  circle: { width: 66, height: 66, borderRadius: 5, backgroundColor: colors.background },
  categoryLabel: { textAlign: 'center', fontSize: 11, color: colors.gold },
  center: { textAlign: 'center' },
  tile: { width: '48%', gap: 7, alignItems: 'center', borderWidth: 1, borderColor: colors.border, padding: 10, borderRadius: 10 },
  tileImage: { width: '100%', height: 96, borderRadius: 6 },
  banner: { width: '100%', height: 142, borderRadius: 12 },
  hero: { width: '100%', aspectRatio: 1, backgroundColor: colors.background, borderRadius: 12 },
  thumb: { width: 55, height: 55, borderRadius: 7 },
  price: { fontSize: 19, color: colors.gold },
  screenTitle: { fontSize: 19, lineHeight: 28 },
  overlay: { flex: 1, backgroundColor: '#0006', justifyContent: 'flex-end' },
  sheet: { flexGrow: 0, maxHeight: '84%', backgroundColor: colors.white, borderTopLeftRadius: 16, borderTopRightRadius: 16 },
});

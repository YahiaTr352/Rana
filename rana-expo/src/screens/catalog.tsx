import { Children, type ComponentRef, useCallback, useEffect, useRef, useState } from 'react';
import { Modal, Platform, Pressable, RefreshControl, ScrollView, Share, StyleSheet, View, useWindowDimensions } from 'react-native';
import { router, useFocusEffect, useLocalSearchParams, useNavigation } from 'expo-router';
import type { DrawerNavigationProp } from 'expo-router/drawer';
import type { ParamListBase } from 'expo-router/react-navigation';
import { SafeAreaView } from 'react-native-safe-area-context';
import Animated, { useAnimatedStyle, useReducedMotion, useSharedValue, withSpring, withTiming } from 'react-native-reanimated';
import { BrandMark, EditorialCover, Reveal } from '../components/editorial';
import { ProductGallery } from '../components/product-gallery';
import { ProductCartButtons } from '../components/cart-add-flight';
import { ShimmerBlock, ShimmerGroup } from '../components/shimmer';
import { art, Button, Choice, colors, directionStyle, Display, Field, Icon, IconButton, Label, Notice, Page, PaginationStatus, Photo, Result, RowView, Section, styles, TextButton, Top } from '../components/ui';
import { htmlText, item, key, type Row, rows, str } from '../lib/api';
import { useScrollPages } from '../lib/pagination';
import { useAction, useQuery } from '../lib/query';
import { useRana } from '../lib/state';

const sections = [
  { key: 'best', title: 'best_sellers', path: 'products/best-seller' },
  { key: 'featured', title: 'featured_products', path: 'products/featured' },
  { key: 'latest', title: 'new_products', path: 'products/new-arrived' },
];

const AnimatedPressable = Animated.createAnimatedComponent(Pressable);

function HomeSection({ title, onPress, children }: { title: string; onPress?: () => void; children: React.ReactNode }) {
  const { t } = useRana();
  const heading = <RowView style={catalog.homeHeading}>
    <Display style={catalog.homeTitle}>{title}</Display>
    {onPress && <Label style={catalog.viewAll}>{t('view_all')}</Label>}
  </RowView>;
  return <View style={catalog.homeSection}>
    {onPress ? <Pressable accessibilityRole="button" accessibilityLabel={title + ', ' + t('view_all')} onPress={onPress}>
      {heading}
    </Pressable> : heading}
    {children}
  </View>;
}

function HomeSkeleton() {
  const { t } = useRana();
  return <ShimmerGroup>
    <HomeSection title={t('new_products')}>
      <View style={catalog.homeProductList}><ProductSkeletonGrid /></View>
    </HomeSection>
    <HomeSection title={t('explore_categories')}>
      <View style={catalog.homeCategoryList}><Horizontal>{[0, 1, 2].map(index =>
        <CategorySkeleton key={index} compact />)}</Horizontal></View>
    </HomeSection>
    <HomeSection title={t('featured_products')}>
      <View style={catalog.homeProductList}>
        <Horizontal>{[0, 1, 2].map(index => <ProductSkeletonCard key={index} narrow />)}</Horizontal>
      </View>
    </HomeSection>
  </ShimmerGroup>;
}

function ProductSkeletonCard({ narrow }: { narrow?: boolean }) {
  const { width } = useWindowDimensions();
  const railWidth = Math.min(212, Math.max(118, (width - 42) * 0.49));
  return <View style={[catalog.product, narrow && { width: railWidth }]}>
    <ShimmerBlock style={catalog.skeletonPhoto} />
    <View style={catalog.productText}>
      <ShimmerBlock style={catalog.skeletonLine} />
      <ShimmerBlock style={catalog.skeletonShort} />
    </View>
  </View>;
}

function ProductSkeletonGrid() {
  return <RowView style={catalog.grid}>
    {[0, 1, 2, 3].map(index => <ProductSkeletonCard key={index} />)}
  </RowView>;
}

const productKey = (product: Row) => str(product.id) || str(product.slug);
const showProduct = (product: Row) => {
  const id = productKey(product);
  if (id) router.push({ pathname: '/product/[id]', params: { id } });
};

export function ProductCard({ product, narrow = false, onOpen = showProduct }: { product: Row; narrow?: boolean; onOpen?: (product: Row) => void }) {
  const { t, currencyText } = useRana();
  const { width } = useWindowDimensions();
  const railWidth = Math.min(212, Math.max(118, (width - 42) * 0.49));
  const reducedMotion = useReducedMotion();
  const scale = useSharedValue(1);
  const motion = useAnimatedStyle(() => ({ transform: [{ scale: scale.get() }] }));
  const name = str(product.name, t('product'));
  return <AnimatedPressable accessibilityRole="button" accessibilityLabel={name}
    style={[catalog.product, narrow && { width: railWidth }, motion]} onPress={() => onOpen(product)}
    onPressIn={() => { if (!reducedMotion) scale.set(withTiming(0.98, { duration: 100 })); }}
    onPressOut={() => { if (!reducedMotion) scale.set(withSpring(1, { damping: 21, stiffness: 275 })); }}>
    <View style={catalog.productFrame}>
      <Photo value={product.thumbnail_image ?? product.image} style={catalog.productImage} catalogMedia />
      {product.has_discount === true && !!str(product.discount) &&
        <View style={catalog.discount}><Label weight="bold" style={catalog.discountText}>{str(product.discount)}</Label></View>}
    </View>
    <View style={catalog.productText}>
      {!!str(product.category) && <Label numberOfLines={1} style={catalog.categoryLabel}>{str(product.category)}</Label>}
      <Label numberOfLines={2} weight="medium" style={catalog.productName}>{name}</Label>
      <RowView style={catalog.prices}>
        <Label weight="bold" style={catalog.priceText}>{currencyText(product.main_price ?? product.price, true)}</Label>
        {product.has_discount === true && <Label style={[styles.muted, catalog.slash]}>{currencyText(product.stroked_price, true)}</Label>}
      </RowView>
    </View>
  </AnimatedPressable>;
}

function ProductGrid({ products, onOpen }: { products: Row[]; onOpen?: (product: Row) => void }) {
  return <RowView style={catalog.grid}>
    {products.map(product => <ProductCard key={productKey(product)} product={product} onOpen={onOpen} />)}
  </RowView>;
}

function HomeCollection({ section, response, reload }: { section: typeof sections[number]; response: RowValue; reload: () => void }) {
  const { t } = useRana();
  const entries = rows(response);
  if (response && !entries.length && section.key !== 'latest') return null;
  const browse = () => router.push({ pathname: '/products', params: { feed: section.key } });
  return <HomeSection title={t(section.title)} onPress={browse}>
    <View style={catalog.homeProductList}>
      {response ? section.key === 'latest' ? <ProductGrid products={entries.slice(0, 4)} /> :
        <Horizontal>{entries.map(product => <ProductCard key={productKey(product)} product={product} narrow />)}</Horizontal> :
        <Notice message={t('request_failed')} retry={reload} error />}
    </View>
  </HomeSection>;
}

function Horizontal({ children }: { children: React.ReactNode }) {
  const { rtl } = useRana();
  const scroll = useRef<ComponentRef<typeof ScrollView>>(null);
  const initialDirection = useRef<boolean | undefined>(undefined);
  return <ScrollView key={String(rtl)} ref={scroll} horizontal showsHorizontalScrollIndicator={false}
    style={catalog.leftToRight}
    onContentSizeChange={width => {
      if (width <= 0 || initialDirection.current === rtl) return;
      initialDirection.current = rtl;
      if (rtl) scroll.current?.scrollToEnd({ animated: false });
    }}
    contentContainerStyle={[catalog.horizontal, catalog.leftToRight, rtl && catalog.horizontalEnd]}>
    {rtl ? Children.toArray(children).reverse() : children}
  </ScrollView>;
}

function CategoryTile({ entry, onPress }: { entry: Row; onPress: () => void }) {
  const title = str(entry.name ?? entry.title);
  return <Pressable accessibilityRole="button" accessibilityLabel={title} style={catalog.tile} onPress={onPress}>
    <Photo value={categoryPhoto(entry)} style={catalog.tileImage} fit="contain" catalogMedia />
    <Label numberOfLines={2} style={catalog.center} weight="medium">{title}</Label>
  </Pressable>;
}

const categoryPhoto = (entry: Row) => [entry.banner, entry.icon, entry.logo, entry.image, entry.photo, entry.avatar].find(value => !!str(value));

function BrowseCategory({ entry, compact = false }: { entry: Row; compact?: boolean }) {
  const { rtl } = useRana();
  const title = str(entry.name ?? entry.title);
  return <Pressable accessibilityRole="button" accessibilityLabel={title}
    style={({ pressed }) => [catalog.browseCard, compact && catalog.browseCompact, pressed && catalog.cardPressed]}
    onPress={() => router.push({ pathname: '/products', params: { category: str(entry.id), title } })}>
    <Photo value={categoryPhoto(entry)} style={catalog.browsePhoto} catalogMedia />
    <RowView style={[catalog.browseCaption, directionStyle(rtl ? 'rtl' : 'ltr')]}>
      <Label weight="medium" numberOfLines={compact ? 1 : 2} style={[styles.flex, catalog.browseTitle]}>{title}</Label>
      <View style={catalog.browseArrow}>
        <Icon name={rtl ? 'arrow-back' : 'arrow-forward'} size={13} color={colors.espresso} />
      </View>
    </RowView>
  </Pressable>;
}

function CategorySkeleton({ compact = false }: { compact?: boolean }) {
  return <View style={[catalog.browseCard, compact && catalog.browseCompact]}>
    <ShimmerBlock style={catalog.browsePhoto} />
    <RowView style={catalog.browseCaption}>
      <ShimmerBlock style={catalog.categoryLine} />
      <ShimmerBlock style={catalog.browseArrow} />
    </RowView>
  </View>;
}

function sliders(value: Row): Row[] {
  return rows(value).map(row => ({ ...row, photo: row.photo ?? row.image ?? row.image_url }));
}

function Carousel({ images }: { images: Row[] }) {
  const window = useWindowDimensions();
  const viewport = Math.min(window.width, 600);
  const width = Math.round(viewport * 0.9);
  const inset = (viewport - width) / 2;
  const [active, setActive] = useState(0);
  const slider = useRef<ComponentRef<typeof ScrollView>>(null);
  const activeIndex = useRef(0);
  const { rtl, t } = useRana();
  const reducedMotion = useReducedMotion();
  const offsetFor = useCallback((index: number) => (rtl ? images.length - 1 - index : index) * width, [images.length, rtl, width]);
  const initialized = useRef(false);
  useEffect(() => {
    if (images.length < 2 || reducedMotion) return;
    const timer = setInterval(() => {
      const next = (activeIndex.current + 1) % images.length;
      slider.current?.scrollTo({ x: offsetFor(next), animated: rtl ? next !== 0 : true });
    }, 3500);
    return () => clearInterval(timer);
  }, [images.length, offsetFor, reducedMotion, rtl]);
  if (!images.length) return null;
  return <View style={catalog.carousel}>
    <ScrollView ref={slider} horizontal snapToInterval={width} decelerationRate="fast" showsHorizontalScrollIndicator={false} scrollEventThrottle={80}
      style={catalog.leftToRight} contentContainerStyle={[catalog.leftToRight, { paddingHorizontal: inset }]}
      onContentSizeChange={contentWidth => {
        if (initialized.current || contentWidth < width) return;
        initialized.current = true;
        slider.current?.scrollTo({ x: offsetFor(0), animated: false });
      }}
      onScroll={event => {
        if (!initialized.current) return;
        const position = Math.max(0, Math.min(images.length - 1, Math.round(event.nativeEvent.contentOffset.x / width)));
        const index = rtl ? images.length - 1 - position : position;
        activeIndex.current = index;
        setActive(index);
      }}>
      {(rtl ? [...images].reverse() : images).map((entry, position) => {
        const index = rtl ? images.length - 1 - position : position;
        const link = str(entry.link ?? entry.url);
        return <Pressable key={index} disabled={!link.includes('/product/')} accessibilityLabel={t('promotion') + ' ' + (index + 1)}
          onPress={() => router.push({ pathname: '/product/[id]', params: { id: link.split('/product/')[1].split(/[?#/]/)[0] } })}>
          <Photo value={entry.photo} fallback={art.banner} style={{ width, height: 122 }} catalogMedia />
        </Pressable>;
      })}
    </ScrollView>
    {images.length > 1 && <RowView style={catalog.dots}>{images.map((_, index) =>
      <View key={index} style={[catalog.dot, index === active && catalog.activeDot]} />)}</RowView>}
  </View>;
}

export function Home() {
  const { call, t, language, rtl } = useRana();
  const navigation = useNavigation<DrawerNavigationProp<ParamListBase>>('/(shop)');
  const load = useCallback(async (signal: AbortSignal) => {
    const paths = ['sliders', 'categories/home', ...sections.map(section => section.path)];
    const responses = await Promise.allSettled(paths.map(path => call(path, { signal })));
    if (responses.every(response => response.status === 'rejected')) {
      const first = responses[0];
      if (first.status === 'rejected') throw first.reason;
    }
    return responses.map(response => response.status === 'fulfilled' ? response.value : null);
  }, [call]);
  const query = useQuery<RowValue[]>(load, []);
  const [sliderData, categories, best, featured, latest] = query.data;
  const campaign = sliderData ? sliders(sliderData) : [];
  return <View style={styles.page}>
    <RowView style={catalog.header}>
      <IconButton name="menu-outline" label={t('menu')} onPress={() => navigation.openDrawer()} />
      <View style={styles.flex}><BrandMark /></View>
      <IconButton name="notifications-outline" label={t('notifications')}
        onPress={() => router.push('/notifications')} />
    </RowView>
    <ScrollView contentContainerStyle={catalog.homeBody} refreshControl={<RefreshControl refreshing={query.busy} onRefresh={query.reload} />}>
      <View style={catalog.homeGutter}>
        <Pressable accessibilityRole="button" accessibilityLabel={t('search_products')} onPress={() => router.navigate('/discover')}>
          <RowView style={catalog.searchEntry}>
            <Icon name="search-outline" color={colors.gold} size={19} />
            <Label style={styles.flex}>{t('search_products')}</Label>
            <Icon name={rtl ? 'arrow-back' : 'arrow-forward'} size={17} color={colors.gold} />
          </RowView>
        </Pressable>
        <RowView style={catalog.quickLinks}>
          <CatalogShortcut title={t('categories')} icon="grid-outline" onPress={() => router.push('/categories')} />
          <CatalogShortcut title={t('brands')} icon="pricetags-outline" onPress={() => router.push('/brands')} />
          <CatalogShortcut title={t('Flash Deal')} icon="flash-outline" onPress={() => router.navigate('/flash')} />
        </RowView>
        <Reveal>
          <EditorialCover source={art.editorialPlum} title={t('editorial_title')} action={t('editorial_action')}
            onPress={() => router.push({ pathname: '/products', params: { feed: 'latest' } })} />
        </Reveal>
      </View>
      {query.busy ? <HomeSkeleton /> : <Result {...query}>
        <HomeCollection section={sections[2]} response={latest} reload={query.reload} />
        <HomeSection title={t('explore_categories')} onPress={() => router.push('/categories')}>
          {categories ? <View style={catalog.homeCategoryList}><Horizontal>{rows(categories).slice(0, 4).map(entry =>
            <BrowseCategory key={str(entry.id)} entry={entry} compact />)}</Horizontal></View> :
            <Notice message={t('request_failed')} retry={query.reload} error />}
        </HomeSection>
        <HomeSection title={t('editorial_stories')}><View style={catalog.homeProductList}><EditorialStories /></View></HomeSection>
        <HomeCollection section={sections[1]} response={featured} reload={query.reload} />
        <HomeCollection section={sections[0]} response={best} reload={query.reload} />
        {campaign.length > 0 && <HomeSection title={t('promotions')}>
          <Carousel key={language} images={campaign} />
        </HomeSection>}
      </Result>}
    </ScrollView>
  </View>;
}
type RowValue = Row | null;

function CatalogShortcut({ title, icon, onPress }: { title: string; icon: 'grid-outline' | 'pricetags-outline' | 'flash-outline'; onPress: () => void }) {
  return <Pressable accessibilityRole="button" accessibilityLabel={title} onPress={onPress}
    style={({ pressed }) => [catalog.shortcut, pressed && catalog.cardPressed]}>
    <Icon name={icon} size={18} color={colors.gold} />
    <Label weight="medium" numberOfLines={2} style={catalog.shortcutText}>{title}</Label>
  </Pressable>;
}

export function Discover() {
  const { call, t } = useRana();
  const [search, setSearch] = useState('');
  const load = useCallback(async (signal: AbortSignal) => rows(await call('categories', { signal })), [call]);
  const categories = useQuery(load, []);
  const submit = () => router.push({ pathname: '/products', params: { search: search.trim() } });
  return <ScrollView style={styles.page} contentContainerStyle={catalog.discoverBody} keyboardShouldPersistTaps="handled"
    refreshControl={<RefreshControl refreshing={categories.busy && !!categories.data.length} onRefresh={categories.reload} tintColor={colors.gold} />}>
    <View style={catalog.discoverIntro}>
      <BrandMark />
      <Display style={catalog.discoverTitle}>{t('discover_title')}</Display>
      <Label style={styles.muted}>{t('discover_caption')}</Label>
    </View>
    <RowView style={catalog.searchBox}>
      <IconButton name="search-outline" color={colors.gold} label={t('search_products')} onPress={submit} />
      <View style={styles.flex}><Field label={t('search_products')} hideLabel borderless value={search}
        placeholder={t('search_products')} onChangeText={setSearch} keyboardType="web-search" returnKeyType="search" onSubmitEditing={submit} /></View>
    </RowView>
    <Section title={t('explore_categories')}>
      {categories.busy ? <ShimmerGroup style={[catalog.grid, catalog.skeletonGrid]}>
        {[0, 1, 2, 3].map(index => <CategorySkeleton key={index} />)}
      </ShimmerGroup> : <Result {...categories} empty={!categories.data.length ? t('empty_list') : undefined}>
        <RowView style={catalog.grid}>{categories.data.map(entry =>
          <BrowseCategory key={str(entry.id)} entry={entry} />)}</RowView>
      </Result>}
    </Section>
    <Section title={t('editorial_stories')}><EditorialStories /></Section>
  </ScrollView>;
}

function EditorialStories() {
  const { t } = useRana();
  return <Reveal>
    <RowView style={catalog.stories}>
      <EditorialCover source={art.editorialNoir} title={t('discover_noir')} action={t('featured_products')} compact
        onPress={() => router.push({ pathname: '/products', params: { feed: 'featured' } })} />
      <EditorialCover source={art.editorialDetail} title={t('discover_detail')} action={t('shop_collections')} compact
        onPress={() => router.push('/products')} />
    </RowView>
  </Reveal>;
}

type Filters = { category_id: string; brand_id: string; rate: string; price_from: string; price_to: string };
const blankFilters: Filters = { category_id: '', brand_id: '', rate: '', price_from: '', price_to: '' };

export function Products() {
  const params = useLocalSearchParams<{ category?: string; brand?: string; title?: string; feed?: string; flash?: string; related?: string; search?: string }>();
  const { call, t, rtl } = useRana();
  const [input, setInput] = useState(params.search ?? '');
  const [search, setSearch] = useState(params.search ?? '');
  const [sort, setSort] = useState('DESC');
  const initial = { ...blankFilters, category_id: params.category ?? '', brand_id: params.brand ?? '' };
  const [filters, setFilters] = useState(initial);
  const [draft, setDraft] = useState(filters);
  const [showFilters, setShowFilters] = useState(false);
  const scroll = useRef<ComponentRef<typeof ScrollView>>(null);
  const position = useRef(0);
  const returnPosition = useRef<number | undefined>(undefined);
  useFocusEffect(useCallback(() => {
    if (returnPosition.current === undefined) return;
    const frame = requestAnimationFrame(() => {
      const y = returnPosition.current;
      returnPosition.current = undefined;
      if (y !== undefined) scroll.current?.scrollTo({ y, animated: false });
    });
    return () => cancelAnimationFrame(frame);
  }, []));
  const feed = sections.find(section => section.key === params.feed);
  const filtered = search || Object.values(filters).some(Boolean) || sort !== 'DESC' || params.flash || params.related;
  const requestPage = useCallback((page: number, signal?: AbortSignal) => call(!filtered && feed ? feed.path : 'filter-products', {
    signal, query: { page, search, sort, ...filters, flash_id: params.flash, related_product_id: params.related },
  }), [call, feed, filtered, filters, params.flash, params.related, search, sort]);
  const query = useScrollPages(requestPage);
  const categoryPath = params.category ? 'sub-categories/' + key(params.category) : 'categories';
  const loadOptions = useCallback(async (signal: AbortSignal) => {
    if (!showFilters) return { categories: [], brands: [] };
    const [categories, brands] = await Promise.all([call(categoryPath, { signal }), call('brands', { signal })]);
    return { categories: rows(categories), brands: rows(brands) };
  }, [call, categoryPath, showFilters]);
  const options = useQuery(loadOptions, { categories: [], brands: [] });
  const { items: products, meta } = query;
  const reset = () => {
    returnPosition.current = undefined;
    position.current = 0;
    scroll.current?.scrollTo({ y: 0, animated: false });
  };
  const submit = () => {
    const nextSearch = input.trim();
    if (nextSearch === search) return;
    reset();
    setSearch(nextSearch);
  };
  const title = params.title || t(feed?.title ?? 'products');
  return <Page title={title} refreshing={query.busy && !!products.length} reload={() => { reset(); query.reload(); }}
    {...query.scrollEvents} scrollRef={scroll} onScroll={event => {
      position.current = Math.max(0, event.nativeEvent.contentOffset.y);
      query.scrollEvents.onScroll(event);
    }}>
    <RowView style={catalog.searchBox}>
      <IconButton name="search-outline" label={t('Search')} color={colors.gold} onPress={submit} />
      <View style={styles.flex}><Field label={t('search_products')} hideLabel borderless placeholder={t('search_products')}
        keyboardType="web-search" value={input} onChangeText={setInput} returnKeyType="search" onSubmitEditing={submit} /></View>
    </RowView>
    <RowView style={catalog.filterBar}>
      <Label style={[styles.flex, styles.muted]}>{t('result')} {str(meta.total, String(products.length))}</Label>
      <TextButton title={t(sort === 'DESC' ? 'newest_first' : 'oldest_first')}
        onPress={() => { reset(); setSort(sort === 'DESC' ? 'ASC' : 'DESC'); }} />
      <Pressable accessibilityRole="button" accessibilityLabel={t('filter')} accessibilityState={{ expanded: showFilters }}
        onPress={() => { setDraft(filters); setShowFilters(true); }}>
        <RowView style={catalog.filterButton}>
          <Icon name="options-outline" color={colors.gold} size={17} />
          <Label weight="medium" style={catalog.filterLabel}>{t('filter')}</Label>
        </RowView>
      </Pressable>
    </RowView>
    {query.busy ? <ShimmerGroup><ProductSkeletonGrid /></ShimmerGroup> : <Result {...query} empty={!products.length ? t('no_products') : undefined}>
      <ProductGrid products={products} onOpen={product => {
        if (!productKey(product)) return;
        returnPosition.current = position.current;
        showProduct(product);
      }} />
    </Result>}
    <PaginationStatus {...query.next} />
    <Modal visible={showFilters} transparent animationType="slide" onRequestClose={() => setShowFilters(false)}>
      <View style={[catalog.overlay, directionStyle(rtl ? 'rtl' : 'ltr')]}><ScrollView style={catalog.sheet}
        accessibilityViewIsModal keyboardShouldPersistTaps="handled" contentContainerStyle={{ padding: 20, gap: 10 }}>
        <RowView style={{ justifyContent: 'space-between' }}>
          <Display>{t('filter')}</Display>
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
        <Button title={t('apply')} onPress={() => { reset(); setFilters(draft); setShowFilters(false); }} />
        <Button title={t('clear_filters')} outline onPress={() => { reset(); setDraft(initial); setFilters(initial); setShowFilters(false); }} />
      </ScrollView></View>
    </Modal>
  </Page>;
}

type Collection = 'categories' | 'brands' | 'stars';

export function Collections({ type }: { type: Collection }) {
  const { call, t } = useRana();
  const request = useCallback((page: number, signal: AbortSignal) =>
    call(type === 'stars' ? 'celebrities' : type, { signal, query: { page } }), [call, type]);
  const query = useScrollPages(request);
  const open = (entry: Row) => {
    const id = str(entry.id);
    const title = str(entry.name);
    if (type === 'stars') router.push({ pathname: '/star/[id]', params: { id } });
    else router.push({ pathname: '/products', params: { brand: id, title } });
  };
  return <Page title={t(type)} refreshing={query.busy && (type !== 'categories' || !!query.items.length)}
    reload={query.reload} {...query.scrollEvents}>
    {type === 'brands' && <Photo fallback={art.brand} style={catalog.banner} />}
    {type === 'categories' && query.busy ? <ShimmerGroup style={[catalog.grid, catalog.skeletonGrid]}>
      {[0, 1, 2, 3].map(index => <CategorySkeleton key={index} />)}
    </ShimmerGroup> : <Result {...query} empty={!query.items.length ? t('empty_list') : undefined}>
      <RowView style={catalog.grid}>{query.items.map(entry => type === 'categories' ?
        <BrowseCategory key={str(entry.id)} entry={entry} /> :
        <CategoryTile key={str(entry.id)} entry={entry} onPress={() => open(entry)} />)}</RowView>
    </Result>}
    <PaginationStatus {...query.next} />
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

function ProductContent({ product, refreshing, reload }: { product: Row; refreshing: boolean; reload: () => void }) {
  const { call, t, session, changed, currencyText } = useRana();
  const id = productKey(product);
  const photos = rows(product.photos);
  const options = rows(product.choice_options);
  const productColors = rows(product.colors);
  const [selected, setSelected] = useState(options.map(option => str(Array.isArray(option.options) ? option.options[0] : '')));
  const [selectedColor, setColor] = useState(str(productColors[0]?.name));
  const [activePhoto, setPhoto] = useState<number>();
  const [galleryIndex, openGallery] = useState<number>();
  const [quantity, setQuantity] = useState(1);
  const [notice, setNotice] = useState('');
  const [addition, setAddition] = useState<{ photo: unknown }>();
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
  const variantStock = variation?.qty ?? variation?.quantity ?? variation?.stock;
  const verifiedStock = variantStock ?? (!options.length && !productColors.length ? product.current_stock : undefined);
  const amount = Number(variantStock ?? product.current_stock);
  const available = !Number.isFinite(amount) || amount > 0;
  const stockLabel = !available ? t('sold_out') :
    verifiedStock != null && Number.isFinite(Number(verifiedStock)) && Number(verifiedStock) > 0 ? t('in_stock') : '';
  const photo = photos[activePhoto ?? -1]?.path ?? photos.find(photo => variant && photo.variant === variant)?.path ??
    photos.find(photo => selectedColor && str(photo.variant).startsWith(selectedColor))?.path ?? photos[0]?.path ?? product.thumbnail_image;
  const photoPaths = [...new Set([...photos.map(entry => str(entry.path)), str(photo)].filter(Boolean))];
  const rating = Number(query.data.rating.rating ?? product.rating) || 0;
  const add = (buy = false) => {
    if (!session) { router.push('/login'); return; }
    setNotice('');
    void action.run(async () => {
      await call('carts/add', { body: { user_id: session.user.id, id: product.id, quantity, variant } });
      changed();
      setNotice(t('added_to_cart'));
      if (buy) router.navigate('/cart');
      else setAddition({ photo });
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
    <Top title={str(product.name, t('product'))} right={<IconButton name="share-social-outline" label={t('share')}
      onPress={() => { void share().catch(() => undefined); }} />} />
    <ScrollView contentContainerStyle={catalog.productScroll} refreshControl={<RefreshControl refreshing={refreshing} onRefresh={reload} />}>
      <Pressable style={catalog.productHeroFrame} accessibilityRole="button" accessibilityLabel={t('open_image_gallery')} disabled={!photoPaths.length}
        onPress={() => openGallery(Math.max(0, photoPaths.indexOf(str(photo))))}>
        <Photo value={photo} style={catalog.hero} catalogMedia />
        {photoPaths.length > 0 && <RowView style={catalog.galleryButton}>
          {photoPaths.length > 1 && <Label style={catalog.photoIndex}>{Math.max(0, photoPaths.indexOf(str(photo))) + 1} / {photoPaths.length}</Label>}
          <Icon name="expand-outline" size={17} color={colors.espresso} />
        </RowView>}
      </Pressable>
      {galleryIndex !== undefined && <ProductGallery photos={photoPaths} initialIndex={galleryIndex} onClose={() => openGallery(undefined)} />}
      <View style={styles.body}>
        {!!photos.length && <Horizontal>{photos.map((picture, index) => {
          const active = picture.path === photo;
          return <Pressable key={index} accessibilityRole="button" accessibilityState={{ selected: active }}
            accessibilityLabel={t('product') + ' ' + (index + 1)} onPress={() => setPhoto(index)}
            style={[catalog.thumbFrame, active && catalog.thumbActive]}>
            <Photo value={picture.path} style={catalog.thumb} catalogMedia />
          </Pressable>;
        })}</Horizontal>}
        <Display style={catalog.screenTitle}>{str(product.name)}</Display>
        <RowView>
          <Pressable accessibilityRole="button" accessibilityLabel={t('reviews')} style={styles.flex}
            onPress={() => router.push({ pathname: '/reviews/[id]', params: { id } })}>
            <RowView style={catalog.rating}>
              {[1, 2, 3, 4, 5].map(star => <Icon key={star} size={22} name={rating >= star - 0.5 && rating < star ? 'star-half' : 'star'}
                color={rating >= star - 0.5 ? '#FFC107' : colors.border} />)}
              <Label style={styles.muted}>{'(' + str(product.rating_count, '0') + ')'}</Label>
            </RowView>
          </Pressable>
          <IconButton name={wishlisted ? 'heart' : 'heart-outline'} color="#E8421C" label={t('favorite')} onPress={toggleWish} />
        </RowView>
        <RowView style={catalog.priceLine}>
          <Label weight="bold" style={catalog.price}>{price}</Label>
          {product.has_discount === true && <Label style={catalog.slash}>{currencyText(product.stroked_price, true)}</Label>}
          {!!stockLabel && <Label accessibilityLiveRegion="polite" weight="medium"
            style={[catalog.stock, !available && catalog.stockUnavailable]}>{stockLabel}</Label>}
        </RowView>
        <View style={catalog.variantPanel}>
          {!!productColors.length && <Section title={t('color')}><Horizontal>
            {productColors.map(color => <Choice key={str(color.name)} active={selectedColor === color.name} label={str(color.name)} onPress={() => { setColor(str(color.name)); setPhoto(undefined); setQuantity(1); }} />)}
          </Horizontal></Section>}
          {options.map((option, index) => <Section key={str(option.name, String(index))} title={str(option.title)}>
            <Horizontal>{(Array.isArray(option.options) ? option.options : []).map(value => <Choice key={str(value)} active={selected[index] === str(value)} label={str(value)} onPress={() => {
              setSelected(previous => previous.map((current, i) => i === index ? str(value) : current)); setPhoto(undefined); setQuantity(1);
            }} />)}</Horizontal>
          </Section>)}
          <RowView><Label style={styles.flex}>{t('quantity')}</Label>
            <IconButton name="remove-circle-outline" label={t('less')} onPress={() => setQuantity(Math.max(1, quantity - 1))} />
            <Label weight="bold">{quantity}</Label>
            <IconButton name="add-circle-outline" label={t('more')} onPress={() => {
              if (available && (!Number.isFinite(amount) || quantity < amount)) setQuantity(quantity + 1);
            }} />
          </RowView>
        </View>
        <Section title={t('description')}><Label>{htmlText(product.description)}</Label></Section>
        {!!query.data.related.length && <Section title={t('related_products')} action={() => router.push({ pathname: '/products', params: { related: id, title: t('related_products') } })}>
          <Horizontal>{query.data.related.map(entry => <ProductCard key={productKey(entry)} product={entry} narrow />)}</Horizontal>
        </Section>}
      </View>
    </ScrollView>
    {!!notice && <Reveal><View accessibilityLiveRegion="polite"><Notice message={notice} /></View></Reveal>}
    {!!action.error && <Notice message={action.error} error />}
    <View style={catalog.productActions}>
      <RowView style={catalog.footerSummary}>
        <Label numberOfLines={1} style={styles.flex}>{[selectedColor, ...selected].filter(Boolean).join(' · ') || str(product.name)}</Label>
        <Label weight="bold" style={catalog.footerPrice}>{price}</Label>
      </RowView>
      <ProductCartButtons available={available} busy={action.busy} addition={addition} add={add}
        openCart={() => router.navigate(session ? '/cart' : '/login')} />
    </View>
  </>;
}

function ProductDetailSkeleton() {
  return <ShimmerGroup style={styles.flex}>
    <View style={catalog.skeletonDetail}>
      <ShimmerBlock style={catalog.skeletonHero} />
      <View style={styles.body}>
        <RowView>{[0, 1, 2].map(index => <ShimmerBlock key={index} style={catalog.thumb} />)}</RowView>
        <ShimmerBlock style={catalog.skeletonDetailTitle} />
        <ShimmerBlock style={catalog.skeletonLine} />
        <ShimmerBlock style={catalog.skeletonShort} />
      </View>
    </View>
    <RowView style={catalog.productActions}>
      <ShimmerBlock style={catalog.skeletonAction} />
      <ShimmerBlock style={catalog.skeletonAction} />
      <ShimmerBlock style={catalog.skeletonBag} />
    </RowView>
  </ShimmerGroup>;
}

export function Product() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { call, t, rtl } = useRana();
  const load = useCallback(async (signal: AbortSignal) => item(await call('products/' + key(id), { signal })), [call, id]);
  const query = useQuery(load, {});
  return <SafeAreaView style={[styles.page, directionStyle(rtl ? 'rtl' : 'ltr')]}>
    {(query.busy || !!query.error || !query.data.id) && <Top title={t('product')} />}
    {query.busy ? <ProductDetailSkeleton /> : <Result {...query} empty={!query.data.id ? t('no_products') : undefined}>
      <ProductContent key={productKey(query.data)} product={query.data} refreshing={query.busy} reload={query.reload} />
    </Result>}
  </SafeAreaView>;
}

export function Reviews() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { call, t, session } = useRana();
  const request = useCallback((page: number, signal: AbortSignal) => call('reviews/product/' + key(id), { signal, query: { page } }), [call, id]);
  const query = useScrollPages(request);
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
  return <Page title={t('reviews')} refreshing={query.busy} reload={query.reload} {...query.scrollEvents}>
    <Result {...query} empty={!query.items.length ? t('no_reviews') : undefined}>
      {query.items.map((entry, index) => <View key={str(entry.id, String(index))} style={styles.panel}>
        <Label weight="bold">{str(entry.user_name ?? entry.name)}</Label>
        <Label style={{ color: colors.gold }}>{'★'.repeat(Math.max(0, Math.min(5, Number(entry.rating) || 0)))}</Label>
        <Label>{htmlText(entry.comment)}</Label>
      </View>)}
    </Result>
    <PaginationStatus {...query.next} />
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
  header: { paddingHorizontal: 11, minHeight: 54, gap: 6, backgroundColor: colors.background },
  homeBody: { paddingBottom: 30 },
  homeGutter: { paddingHorizontal: 16, gap: 10 },
  searchEntry: { paddingHorizontal: 14, minHeight: 46, borderWidth: 1, borderColor: colors.border, borderRadius: 16, backgroundColor: colors.white },
  searchBox: { paddingHorizontal: 6, minHeight: 50, borderWidth: 1, borderColor: colors.border, borderRadius: 26, backgroundColor: colors.white, gap: 0 },
  filterBar: { gap: 4 },
  filterButton: { gap: 5, minHeight: 43, paddingHorizontal: 10, borderWidth: 1, borderColor: colors.border, borderRadius: 20, backgroundColor: colors.white },
  filterLabel: { fontSize: 11 },
  quickLinks: { gap: 7 },
  shortcut: { flex: 1, flexDirection: 'row', minHeight: 44, paddingVertical: 6, paddingHorizontal: 4, gap: 4, alignItems: 'center', justifyContent: 'center',
    borderRadius: 14, backgroundColor: colors.paper },
  shortcutText: { textAlign: 'center', fontSize: 10, lineHeight: 16 },
  homeHeading: { minHeight: 42, justifyContent: 'space-between', paddingHorizontal: 16 },
  homeTitle: { fontSize: 21, lineHeight: 30, flexShrink: 1 },
  homeSection: { marginTop: 14, gap: 4 },
  viewAll: { fontSize: 11, color: colors.gold },
  homeCategoryList: { paddingHorizontal: 16 },
  homeProductList: { paddingHorizontal: 16 },
  stories: { alignItems: 'stretch' },
  discoverBody: { paddingHorizontal: 18, paddingTop: 10, paddingBottom: 30, gap: 16 },
  discoverIntro: { gap: 5 },
  discoverTitle: { fontSize: 26, lineHeight: 36 },
  browseCard: { width: '48%', borderWidth: 1, borderColor: colors.border, backgroundColor: colors.white,
    borderRadius: 19, padding: 5, overflow: 'hidden' },
  browseCompact: { width: 135 },
  browsePhoto: { width: '100%', aspectRatio: 1.43, borderRadius: 14, backgroundColor: colors.paper },
  browseCaption: { minHeight: 43, paddingStart: 6, paddingEnd: 2, gap: 4 },
  browseTitle: { fontSize: 12, lineHeight: 18 },
  browseArrow: { width: 25, height: 25, borderRadius: 13, backgroundColor: colors.paper, justifyContent: 'center', alignItems: 'center' },
  categoryLine: { height: 10, width: '55%' },
  carousel: { gap: 7 },
  dots: { flexDirection: 'row', gap: 5, alignSelf: 'center' },
  dot: { width: 6, height: 6, borderRadius: 3, backgroundColor: colors.border },
  activeDot: { width: 13, backgroundColor: colors.gold },
  horizontal: { gap: 10, paddingVertical: 3 },
  horizontalEnd: { flexGrow: 1, justifyContent: 'flex-end' },
  leftToRight: directionStyle('ltr'),
  grid: { flexWrap: 'wrap', justifyContent: 'space-between', alignItems: 'stretch', rowGap: 14 },
  product: { width: '48%', backgroundColor: colors.white, borderRadius: 16, overflow: 'hidden', borderWidth: 1, borderColor: colors.border },
  cardPressed: { opacity: 0.76 },
  productFrame: { backgroundColor: colors.paper },
  productImage: { width: '100%', aspectRatio: 0.85, backgroundColor: colors.paper },
  productText: { flex: 1, gap: 3, padding: 9 },
  productName: { fontSize: 13, lineHeight: 20 },
  prices: { gap: 6, flexWrap: 'wrap' },
  priceText: { color: colors.gold, fontSize: 12 },
  discount: { position: 'absolute', top: 8, start: 8, backgroundColor: colors.white, paddingHorizontal: 7, borderRadius: 20 },
  discountText: { color: colors.espresso, fontSize: 10 },
  slash: { textDecorationLine: 'line-through', color: colors.subtle },
  categoryLabel: { fontSize: 10, lineHeight: 16, color: colors.muted },
  center: { textAlign: 'center' },
  tile: { width: '48%', gap: 9, alignItems: 'center', borderWidth: 1, borderColor: colors.border, padding: 10, borderRadius: 16, backgroundColor: colors.white },
  tileImage: { width: '100%', height: 110, borderRadius: 10 },
  banner: { width: '100%', height: 142, borderRadius: 12 },
  hero: { width: '100%', aspectRatio: 0.92, backgroundColor: colors.paper, borderRadius: 22 },
  productHeroFrame: { marginTop: 12, marginHorizontal: 18, borderRadius: 22, overflow: 'hidden' },
  galleryButton: { position: 'absolute', bottom: 12, end: 12, minWidth: 44, minHeight: 44, paddingHorizontal: 11, gap: 7, borderRadius: 22,
    justifyContent: 'center', backgroundColor: colors.white },
  photoIndex: { fontSize: 11, writingDirection: 'ltr' },
  productScroll: { paddingBottom: 8 },
  thumbFrame: { borderWidth: 2, borderColor: 'transparent', borderRadius: 9, overflow: 'hidden' },
  thumbActive: { borderColor: colors.gold },
  thumb: { width: 50, height: 70 },
  rating: { gap: 4 },
  skeletonPhoto: { width: '100%', aspectRatio: 0.85, borderRadius: 0 },
  skeletonLine: { width: '72%', height: 13, marginVertical: 3 },
  skeletonShort: { width: '39%', height: 10, marginVertical: 3 },
  skeletonGrid: { flexDirection: 'row' },
  skeletonDetail: { flex: 1, overflow: 'hidden' },
  skeletonHero: { aspectRatio: 0.92, marginTop: 12, marginHorizontal: 18, borderRadius: 22 },
  skeletonDetailTitle: { width: '80%', height: 26 },
  skeletonAction: { flex: 1, height: 48, borderRadius: 14 },
  skeletonBag: { width: 48, height: 48, borderRadius: 14 },
  variantPanel: { borderRadius: 18, borderWidth: 1, borderColor: colors.border, backgroundColor: colors.white, padding: 12, gap: 7 },
  priceLine: { flexWrap: 'wrap' },
  stock: { color: '#365543', backgroundColor: '#E2EAE0', borderRadius: 12, paddingHorizontal: 9, paddingVertical: 3 },
  stockUnavailable: { color: colors.red, backgroundColor: '#F6E3DF' },
  productActions: { paddingHorizontal: 18, paddingVertical: 8, gap: 5, backgroundColor: colors.white, borderTopWidth: 1, borderTopColor: colors.border },
  footerSummary: { justifyContent: 'space-between' },
  footerPrice: { color: colors.gold },
  price: { fontSize: 19, color: colors.gold },
  screenTitle: { fontSize: 31, lineHeight: 41 },
  overlay: { flex: 1, backgroundColor: '#21151170', justifyContent: 'flex-end' },
  sheet: { flexGrow: 0, maxHeight: '84%', backgroundColor: colors.white, borderTopStartRadius: 24, borderTopEndRadius: 24 },
});

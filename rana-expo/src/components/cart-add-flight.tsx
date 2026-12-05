import { useEffect, useRef } from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import Animated, { cancelAnimation, Easing, interpolate, useAnimatedStyle, useReducedMotion, useSharedValue, withTiming } from 'react-native-reanimated';
import { useRana } from '../lib/state';
import { Button, colors, directionStyle, Icon, Photo, RowView, styles } from './ui';

const size = 38;
type Point = { x: number; y: number };

export function ProductCartButtons({ available, busy, addition, add, openCart }: {
  available: boolean; busy: boolean; addition?: { photo: unknown }; add: (buy?: boolean) => void; openCart: () => void;
}) {
  const { t } = useRana();
  const from = useRef<Point | undefined>(undefined);
  const to = useRef<Point | undefined>(undefined);
  const reducedMotion = useReducedMotion();
  const origin = useSharedValue<Point>({ x: 0, y: 0 });
  const target = useSharedValue<Point>({ x: 0, y: 0 });
  const progress = useSharedValue(1);

  useEffect(() => {
    if (!addition || reducedMotion || !from.current || !to.current) return;
    origin.set(from.current);
    target.set(to.current);
    progress.set(0);
    progress.set(withTiming(1, { duration: 690, easing: Easing.inOut(Easing.cubic) }));
    return () => cancelAnimation(progress);
  }, [addition, origin, progress, reducedMotion, target]);

  const flight = useAnimatedStyle(() => {
    const time = progress.get();
    const source = origin.get();
    const destination = target.get();
    return {
      opacity: interpolate(time, [0, 0.12, 0.78, 0.92, 1], [0, 1, 1, 0, 0]),
      transform: [
        { translateX: source.x + (destination.x - source.x) * time - size / 2 },
        { translateY: source.y + (destination.y - source.y) * time - 49 * Math.sin(Math.PI * time) - size / 2 },
        { scale: interpolate(time, [0, 0.3, 1], [0.6, 1, 0.29]) },
      ],
    };
  });
  const bag = useAnimatedStyle(() => ({
    transform: [{ scale: interpolate(progress.get(), [0, 0.82, 0.91, 1], [1, 1, 1.14, 1]) }],
  }));
  const check = useAnimatedStyle(() => ({ opacity: interpolate(progress.get(), [0, 0.82, 1], [0, 0, 1]) }));

  return <RowView style={cart.buttons}>
    <View style={styles.flex} onLayout={({ nativeEvent: { layout } }) => {
      from.current = { x: layout.x + layout.width / 2, y: layout.y + layout.height / 2 };
    }}>
      <Button title={t('add_to_cart')} outline loading={busy} disabled={!available} onPress={() => add()} />
    </View>
    <Button style={styles.flex} title={t('buy_now')} disabled={!available || busy} onPress={() => add(true)} />
    <Pressable accessibilityRole="button" accessibilityLabel={t('shopping_cart')} onPress={openCart}
      onLayout={({ nativeEvent: { layout } }) => {
        to.current = { x: layout.x + layout.width / 2, y: layout.y + layout.height / 2 };
      }}
      style={({ pressed }) => [cart.target, pressed && styles.faded]}>
      <Animated.View style={[cart.bag, bag]}>
        <Icon name="bag-handle-outline" color={colors.espresso} size={21} />
        {!!addition && <Animated.View style={[cart.check, check]}>
          <Icon name="checkmark" color={colors.white} size={11} />
        </Animated.View>}
      </Animated.View>
    </Pressable>
    {!!addition && !reducedMotion && <View pointerEvents="none" aria-hidden accessibilityElementsHidden importantForAccessibility="no-hide-descendants"
      style={cart.overlay}>
      <Animated.View style={[cart.flight, flight]}>
        <Photo value={addition.photo} style={cart.thumbnail} catalogMedia />
      </Animated.View>
    </View>}
  </RowView>;
}

const cart = StyleSheet.create({
  buttons: { gap: 7, alignItems: 'stretch', overflow: 'visible' },
  target: { width: 48, minHeight: 48, alignItems: 'center', justifyContent: 'center', borderRadius: 14, backgroundColor: colors.paper },
  bag: { alignItems: 'center', justifyContent: 'center' },
  check: { position: 'absolute', top: -5, end: -8, width: 17, height: 17, borderRadius: 9,
    borderWidth: 1, borderColor: colors.white, backgroundColor: colors.espresso, alignItems: 'center', justifyContent: 'center' },
  overlay: { ...StyleSheet.absoluteFill, ...directionStyle('ltr'), zIndex: 3, overflow: 'visible' },
  flight: { position: 'absolute', left: 0, top: 0, width: size, height: size, borderRadius: size / 2,
    borderWidth: 2, borderColor: colors.champagne, backgroundColor: colors.white, overflow: 'hidden' },
  thumbnail: { width: '100%', height: '100%' },
});

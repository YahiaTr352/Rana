import { type ReactNode, useEffect } from 'react';
import { Image, type ImageSource } from 'expo-image';
import { Pressable, StyleSheet, View } from 'react-native';
import Animated, { cancelAnimation, Easing, FadeIn, FadeInUp, ReduceMotion, useAnimatedStyle, useReducedMotion, useSharedValue, withTiming, ZoomIn } from 'react-native-reanimated';
import { art, colors, Display, Icon, Label, RowView } from './ui';
import { useRana } from '../lib/state';

export function Reveal({ children, delay = 0 }: { children: ReactNode; delay?: number }) {
  return <Animated.View entering={FadeInUp.duration(560).delay(delay)
    .easing(Easing.out(Easing.cubic)).reduceMotion(ReduceMotion.System)}>{children}</Animated.View>;
}

export function MotionPhoto({ source, top = '12%' }: { source: ImageSource | number; top?: `${number}%` }) {
  const reducedMotion = useReducedMotion();
  const progress = useSharedValue(0);
  useEffect(() => {
    progress.value = withTiming(1, { duration: 2900, easing: Easing.out(Easing.cubic), reduceMotion: ReduceMotion.System });
    return () => cancelAnimation(progress);
  }, [progress]);
  const motion = useAnimatedStyle(() => ({
    transform: [{ scale: reducedMotion ? 1 : 1.075 - progress.value * 0.075 }],
  }));
  return <Animated.View pointerEvents="none" entering={FadeIn.duration(400).reduceMotion(ReduceMotion.System)} style={StyleSheet.absoluteFill}>
    <Animated.View style={[StyleSheet.absoluteFill, motion]}>
      <Image source={source} contentFit="cover" contentPosition={{ left: '50%', top }} style={StyleSheet.absoluteFill} />
    </Animated.View>
  </Animated.View>;
}

export function EditorialCover({ source, title, caption, action, onPress, compact = false }: {
  source: ImageSource | number; title: string; caption?: string; action: string; onPress: () => void; compact?: boolean;
}) {
  const { rtl } = useRana();
  return <Pressable accessibilityRole="button" accessibilityLabel={title + ', ' + action}
    onPress={onPress} style={({ pressed }) => [editorial.cover, pressed && editorial.pressed]}>
    <View style={[editorial.photo, compact && editorial.compactPhoto]}>
      <MotionPhoto source={source} />
      <View pointerEvents="none" style={editorial.photoInset} />
    </View>
    <View style={editorial.coverBody}>
      <View style={editorial.rule} />
      <Display style={editorial.coverTitle}>{title}</Display>
      {!!caption && <Label style={editorial.coverCaption}>{caption}</Label>}
      <RowView style={editorial.coverAction}>
        <Label weight="bold" style={editorial.actionLabel}>{action}</Label>
        <View style={editorial.actionIcon}><Icon name={rtl ? 'arrow-back-outline' : 'arrow-forward-outline'} color={colors.champagne} size={17} /></View>
      </RowView>
    </View>
  </Pressable>;
}

export function BrandMark({ light = false }: { light?: boolean }) {
  return <RowView style={editorial.brand}>
    <Image source={art.logo} contentFit="contain" style={editorial.brandLogo} />
    <Label accessibilityLanguage="en" weight="bold" style={[editorial.brandType, light && editorial.lightBrand]}>RANA SECRET</Label>
  </RowView>;
}

export function AnimatedBrand() {
  const reducedMotion = useReducedMotion();
  const turn = useSharedValue(0);
  useEffect(() => {
    turn.value = withTiming(1, { duration: 860, easing: Easing.out(Easing.cubic), reduceMotion: ReduceMotion.System });
    return () => cancelAnimation(turn);
  }, [turn]);
  const orbit = useAnimatedStyle(() => ({
    opacity: reducedMotion ? 1 : turn.value,
    transform: [{ rotate: `${reducedMotion ? 28 : turn.value * 112 - 84}deg` }],
  }));
  return <View style={editorial.brandLockup}>
    <View style={editorial.badge}>
      <Animated.View style={[editorial.orbit, orbit]} />
      <View style={editorial.outerRing}>
        <View style={editorial.innerRing}>
          <Animated.View entering={ZoomIn.duration(720).easing(Easing.out(Easing.cubic)).reduceMotion(ReduceMotion.System)}>
            <Image source={art.logo} contentFit="contain" style={editorial.splashLogo} />
          </Animated.View>
        </View>
      </View>
    </View>
    <Reveal delay={150}><Label accessibilityLanguage="en" weight="bold" style={editorial.splashType}>RANA SECRET</Label></Reveal>
  </View>;
}

const editorial = StyleSheet.create({
  cover: { backgroundColor: colors.espresso, borderRadius: 24, overflow: 'hidden' },
  pressed: { opacity: 0.93 },
  photo: { width: '100%', aspectRatio: 1.27, overflow: 'hidden', backgroundColor: colors.espresso },
  compactPhoto: { aspectRatio: 1.85 },
  photoInset: { position: 'absolute', top: 10, end: 10, bottom: 10, start: 10, borderWidth: 1, borderColor: '#F8E5CB70', borderRadius: 15 },
  coverBody: { paddingHorizontal: 20, paddingVertical: 15, gap: 4 },
  rule: { backgroundColor: colors.champagne, width: 25, height: 1, marginBottom: 1 },
  coverTitle: { color: colors.white, fontSize: 33, lineHeight: 44 },
  coverCaption: { color: '#EDDDD0', fontSize: 12, lineHeight: 20 },
  coverAction: { gap: 10, justifyContent: 'space-between', marginTop: 5, paddingTop: 7, borderTopWidth: 1, borderTopColor: '#FFF3E228' },
  actionIcon: { width: 35, height: 35, alignItems: 'center', justifyContent: 'center', borderRadius: 18, borderWidth: 1, borderColor: '#E5C7A05C' },
  actionLabel: { color: colors.champagne, fontSize: 12 },
  brand: { justifyContent: 'center', gap: 7 },
  brandLogo: { width: 31, height: 33 },
  brandType: { fontSize: 13, letterSpacing: 2.7, writingDirection: 'ltr', textAlign: 'center' },
  lightBrand: { color: colors.white },
  brandLockup: { alignItems: 'center', gap: 24 },
  badge: { width: 200, height: 200, justifyContent: 'center', alignItems: 'center' },
  orbit: { ...StyleSheet.absoluteFill, borderRadius: 100, borderWidth: 1, borderColor: '#6F4E37', borderTopColor: colors.champagne, borderBottomColor: '#AB7E53' },
  outerRing: { width: 178, height: 178, borderRadius: 89, borderWidth: 1, borderColor: '#674932', justifyContent: 'center', alignItems: 'center' },
  innerRing: { width: 157, height: 157, borderRadius: 79, borderWidth: 1, borderColor: '#AD845A', justifyContent: 'center', alignItems: 'center' },
  splashLogo: { width: 112, height: 112 },
  splashType: { color: colors.champagne, fontSize: 19, letterSpacing: 6, writingDirection: 'ltr', textAlign: 'center' },
});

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

export function EditorialCover({ source, title, action, onPress, compact = false }: {
  source: ImageSource | number; title: string; action: string; onPress: () => void; compact?: boolean;
}) {
  const { rtl } = useRana();
  if (compact) return <Pressable accessibilityRole="button" accessibilityLabel={title + ', ' + action} onPress={onPress}
    style={({ pressed }) => [editorial.miniCover, pressed && editorial.pressed]}>
    <View style={editorial.miniPhoto}><Image source={source} contentFit="cover"
      contentPosition={{ left: '55%', top: '10%' }} style={StyleSheet.absoluteFill} /></View>
    <RowView style={editorial.miniBody}>
      <Label weight="bold" style={editorial.miniTitle}>{title}</Label>
      <Icon name={rtl ? 'arrow-back-outline' : 'arrow-forward-outline'} color={colors.gold} size={15} />
    </RowView>
  </Pressable>;
  return <Pressable accessibilityRole="button" accessibilityLabel={title + ', ' + action}
    onPress={onPress} style={({ pressed }) => [editorial.cover, pressed && editorial.pressed]}>
    <View style={editorial.photo}>
      <MotionPhoto source={source} top="9%" />
    </View>
    <View style={editorial.coverBody}>
      <RowView style={editorial.coverAction}>
        <View style={editorial.coverCopy}>
          <Display style={editorial.coverTitle}>{title}</Display>
          <Label weight="medium" style={editorial.actionLabel}>{action}</Label>
        </View>
        <View style={editorial.actionIcon}><Icon name={rtl ? 'arrow-back-outline' : 'arrow-forward-outline'} color={colors.espresso} size={17} /></View>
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
  cover: { backgroundColor: colors.espresso, borderRadius: 22, overflow: 'hidden' },
  pressed: { opacity: 0.93 },
  photo: { width: '100%', aspectRatio: 2.15, maxHeight: 216, overflow: 'hidden', backgroundColor: colors.espresso },
  coverBody: { paddingHorizontal: 15, paddingVertical: 9 },
  coverCopy: { flex: 1, gap: 1 },
  coverTitle: { color: colors.white, fontSize: 22, lineHeight: 30 },
  coverAction: { gap: 8, justifyContent: 'space-between' },
  actionIcon: { width: 38, height: 38, alignItems: 'center', justifyContent: 'center', borderRadius: 20, backgroundColor: colors.rose },
  actionLabel: { color: colors.champagne, fontSize: 11, lineHeight: 19 },
  miniCover: { flex: 1, minWidth: 0, borderRadius: 17, overflow: 'hidden', borderWidth: 1, borderColor: colors.border, backgroundColor: colors.white },
  miniPhoto: { aspectRatio: 1.85, overflow: 'hidden', backgroundColor: colors.paper },
  miniBody: { paddingHorizontal: 9, paddingVertical: 7, gap: 3, minHeight: 43, justifyContent: 'space-between' },
  miniTitle: { flexShrink: 1, fontSize: 11, lineHeight: 18 },
  brand: { justifyContent: 'center', gap: 7 },
  brandLogo: { width: 31, height: 33 },
  brandType: { fontSize: 12, letterSpacing: 2.7, writingDirection: 'ltr', textAlign: 'center' },
  lightBrand: { color: colors.white },
  brandLockup: { alignItems: 'center', gap: 24 },
  badge: { width: 200, height: 200, justifyContent: 'center', alignItems: 'center' },
  orbit: { ...StyleSheet.absoluteFill, borderRadius: 100, borderWidth: 1, borderColor: '#654759', borderTopColor: colors.champagne, borderBottomColor: '#AE8091' },
  outerRing: { width: 178, height: 178, borderRadius: 89, borderWidth: 1, borderColor: '#654759', justifyContent: 'center', alignItems: 'center' },
  innerRing: { width: 157, height: 157, borderRadius: 79, borderWidth: 1, borderColor: '#AC8291', justifyContent: 'center', alignItems: 'center' },
  splashLogo: { width: 112, height: 112 },
  splashType: { color: colors.champagne, fontSize: 19, letterSpacing: 6, writingDirection: 'ltr', textAlign: 'center' },
});

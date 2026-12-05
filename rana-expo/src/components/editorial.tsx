import type { ReactNode } from 'react';
import { Image, type ImageSource } from 'expo-image';
import { Pressable, StyleSheet, View } from 'react-native';
import Animated, { Easing, FadeInUp, ReduceMotion, ZoomIn } from 'react-native-reanimated';
import { art, colors, Display, Icon, Label, RowView } from './ui';
import { useRana } from '../lib/state';

export function Reveal({ children, delay = 0 }: { children: ReactNode; delay?: number }) {
  return <Animated.View entering={FadeInUp.duration(560).delay(delay)
    .easing(Easing.out(Easing.cubic)).reduceMotion(ReduceMotion.System)}>{children}</Animated.View>;
}

export function EditorialCover({ source, title, caption, action, onPress }: {
  source: ImageSource | number; title: string; caption?: string; action: string; onPress: () => void;
}) {
  const { rtl } = useRana();
  return <Pressable accessibilityRole="button" accessibilityLabel={title + ', ' + action}
    onPress={onPress} style={({ pressed }) => [editorial.cover, pressed && editorial.pressed]}>
    <Image source={source} contentFit="cover" contentPosition={{ left: '50%', top: '12%' }} style={editorial.photo} />
    <View style={editorial.coverBody}>
      <View style={editorial.rule} />
      <Display style={editorial.coverTitle}>{title}</Display>
      {!!caption && <Label style={editorial.coverCaption}>{caption}</Label>}
      <RowView style={editorial.coverAction}>
        <Label weight="bold" style={editorial.actionLabel}>{action}</Label>
        <Icon name={rtl ? 'arrow-back-outline' : 'arrow-forward-outline'} color={colors.champagne} size={18} />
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
  return <View style={editorial.brandLockup}>
    <Animated.View entering={ZoomIn.duration(800).easing(Easing.out(Easing.cubic)).reduceMotion(ReduceMotion.System)}
      style={editorial.outerRing}>
      <View style={editorial.innerRing}>
        <Image source={art.logo} contentFit="contain" style={editorial.splashLogo} />
      </View>
    </Animated.View>
    <Reveal delay={150}><Label accessibilityLanguage="en" weight="bold" style={editorial.splashType}>RANA SECRET</Label></Reveal>
  </View>;
}

const editorial = StyleSheet.create({
  cover: { backgroundColor: colors.espresso, borderRadius: 24, overflow: 'hidden' },
  pressed: { opacity: 0.93 },
  photo: { width: '100%', aspectRatio: 1.16, backgroundColor: colors.paper },
  coverBody: { paddingHorizontal: 22, paddingVertical: 18, gap: 5 },
  rule: { backgroundColor: colors.champagne, width: 25, height: 1, marginBottom: 1 },
  coverTitle: { color: colors.white, fontSize: 33, lineHeight: 44 },
  coverCaption: { color: '#EDDDD0', fontSize: 12, lineHeight: 20 },
  coverAction: { gap: 9, alignSelf: 'flex-start', paddingTop: 7 },
  actionLabel: { color: colors.champagne, fontSize: 12 },
  brand: { justifyContent: 'center', gap: 7 },
  brandLogo: { width: 31, height: 33 },
  brandType: { fontSize: 13, letterSpacing: 2.7, writingDirection: 'ltr', textAlign: 'center' },
  lightBrand: { color: colors.white },
  brandLockup: { alignItems: 'center', gap: 24 },
  outerRing: { width: 182, height: 182, borderRadius: 91, borderWidth: 1, borderColor: '#674932', justifyContent: 'center', alignItems: 'center' },
  innerRing: { width: 157, height: 157, borderRadius: 79, borderWidth: 1, borderColor: '#AD845A', justifyContent: 'center', alignItems: 'center' },
  splashLogo: { width: 112, height: 112 },
  splashType: { color: colors.champagne, fontSize: 19, letterSpacing: 6, writingDirection: 'ltr', textAlign: 'center' },
});

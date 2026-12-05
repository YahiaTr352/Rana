import { useState } from 'react';
import { Image } from 'expo-image';
import { router } from 'expo-router';
import { StatusBar } from 'expo-status-bar';
import { Pressable, ScrollView, StyleSheet, useWindowDimensions, View } from 'react-native';
import { Gesture, GestureDetector } from 'react-native-gesture-handler';
import Animated, { Easing, FadeIn, ReduceMotion } from 'react-native-reanimated';
import { SafeAreaView } from 'react-native-safe-area-context';
import { BrandMark, Reveal } from '../components/editorial';
import { art, Button, colors, directionStyle, Display, Icon, Label, RowView } from '../components/ui';
import { useRana } from '../lib/state';

const slides = [
  { title: 'intro_style', body: 'intro_style_body', image: art.editorialIvory },
  { title: 'intro_explore', body: 'intro_explore_body', image: art.editorialNoir },
  { title: 'intro_save', body: 'intro_save_body', image: art.editorialDetail },
] as const;

export default function Onboarding() {
  const { t, rtl, language, setLanguage, finishOnboarding, enterGuest } = useRana();
  const { height, width } = useWindowDimensions();
  const compact = height < 735 || width < 350;
  const photoHeight = compact ? Math.max(176, Math.min(320, height * 0.37)) : Math.min(520, height * 0.54);
  const [index, setIndex] = useState(0);
  const [leaving, setLeaving] = useState(false);
  const slide = slides[index];
  const last = index === slides.length - 1;
  const leave = async (browse: boolean) => {
    if (leaving) return;
    setLeaving(true);
    await finishOnboarding();
    if (browse) await enterGuest();
    router.replace(browse ? '/home' : '/login');
  };
  const gesture = Gesture.Pan().activeOffsetX([-25, 25]).failOffsetY([-18, 18]).runOnJS(true).onEnd(({ translationX }) => {
    if (Math.abs(translationX) < 50) return;
    const step = (rtl ? translationX : -translationX) > 0 ? 1 : -1;
    setIndex(current => Math.min(slides.length - 1, Math.max(0, current + step)));
  });
  return <SafeAreaView style={[intro.safe, directionStyle(rtl ? 'rtl' : 'ltr')]} edges={['top', 'bottom']}>
    <StatusBar style="light" />
    <RowView style={intro.header}>
      <BrandMark light />
      <Pressable accessibilityRole="button" onPress={() => void leave(true)} disabled={leaving} style={intro.skip}>
        <Label weight="bold" style={intro.skipText}>{t('skip_intro')}</Label>
      </Pressable>
    </RowView>
    <ScrollView style={intro.scroll} contentContainerStyle={intro.container} keyboardShouldPersistTaps="handled">
      <GestureDetector gesture={gesture} touchAction="pan-y">
        <View style={[intro.frame, { height: photoHeight }]}>
          <Animated.View key={slide.image} style={StyleSheet.absoluteFill}
            entering={FadeIn.duration(400).easing(Easing.out(Easing.cubic)).reduceMotion(ReduceMotion.System)}>
            <Image source={slide.image} contentFit="cover" contentPosition={{ left: '50%', top: '15%' }} style={StyleSheet.absoluteFill} />
          </Animated.View>
          <View pointerEvents="none" style={intro.imageOutline} />
        </View>
      </GestureDetector>
      <View style={intro.details}>
        <Reveal key={slide.title}>
          <Display style={[intro.title, compact && intro.compactTitle]}>{t(slide.title)}</Display>
          <Label style={intro.description}>{t(slide.body)}</Label>
        </Reveal>
        <RowView style={intro.steps}>
          {slides.map((step, position) => <Pressable key={step.title} accessibilityRole="button"
            accessibilityLabel={t(step.title)} accessibilityState={{ selected: position === index }}
            onPress={() => setIndex(position)} style={intro.step}>
            <View style={[intro.dot, position === index && intro.current]} />
          </Pressable>)}
        </RowView>
        <RowView style={intro.actions}>
          {index > 0 && <Pressable accessibilityRole="button" accessibilityLabel={t('previous')} style={intro.back}
            disabled={leaving} onPress={() => setIndex(index - 1)}>
            <Icon name={rtl ? 'arrow-forward' : 'arrow-back'} color={colors.white} size={20} />
          </Pressable>}
          <Button title={t(last ? 'start_shopping' : 'next')} style={intro.primary} loading={leaving}
            onPress={() => last ? void leave(true) : setIndex(index + 1)} />
        </RowView>
        <RowView style={intro.footer}>
          <RowView style={intro.languages}>
            {([['ar', 'العربية'], ['en', 'EN'], ['de', 'DE']] as const).map(([code, title]) =>
              <Pressable key={code} accessibilityRole="button" accessibilityState={{ selected: language === code }} disabled={leaving}
                style={intro.language} onPress={() => void setLanguage(code)}>
                <Label weight={language === code ? 'bold' : 'regular'} style={[intro.languageText, language === code && intro.selected]}>{title}</Label>
              </Pressable>)}
          </RowView>
          <Pressable accessibilityRole="button" disabled={leaving} style={intro.login} onPress={() => void leave(false)}>
            <Label weight="bold" style={intro.selected}>{t('Login')}</Label>
          </Pressable>
        </RowView>
      </View>
    </ScrollView>
  </SafeAreaView>;
}

const intro = StyleSheet.create({
  safe: { flex: 1, backgroundColor: colors.espresso },
  scroll: { flex: 1 },
  container: { flexGrow: 1 },
  header: { justifyContent: 'space-between', paddingHorizontal: 21, minHeight: 56, marginBottom: 3 },
  skip: { minHeight: 44, justifyContent: 'center', paddingHorizontal: 5 },
  skipText: { color: '#EBDACC', fontSize: 12 },
  frame: { marginHorizontal: 16, overflow: 'hidden', borderRadius: 24, backgroundColor: colors.black },
  imageOutline: { ...StyleSheet.absoluteFill, borderRadius: 24, borderWidth: 1, borderColor: '#FFFFFF40' },
  details: { flexGrow: 1, paddingHorizontal: 22, paddingTop: 14, paddingBottom: 5 },
  title: { color: colors.white, fontSize: 35, lineHeight: 46 },
  compactTitle: { fontSize: 30, lineHeight: 39 },
  description: { color: '#EBDACC', fontSize: 13, lineHeight: 22, marginTop: 2 },
  steps: { gap: 2, marginVertical: 3 },
  step: { width: 38, height: 44, justifyContent: 'center', alignItems: 'center' },
  dot: { width: 16, height: 2, borderRadius: 2, backgroundColor: '#9A8072' },
  current: { width: 30, height: 3, backgroundColor: colors.champagne },
  actions: { gap: 9 },
  back: { borderWidth: 1, borderColor: '#89695A', borderRadius: 13, width: 52, height: 53, alignItems: 'center', justifyContent: 'center' },
  primary: { flex: 1, borderColor: '#89572F', backgroundColor: '#754B30' },
  footer: { paddingTop: 3, justifyContent: 'space-between' },
  languages: { gap: 0 },
  language: { minWidth: 40, minHeight: 44, justifyContent: 'center', alignItems: 'center' },
  languageText: { color: '#EBDACC', fontSize: 12 },
  selected: { color: colors.champagne },
  login: { minHeight: 44, justifyContent: 'center' },
});

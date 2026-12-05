import { useState } from 'react';
import { Modal, Pressable, StyleSheet, useWindowDimensions, View } from 'react-native';
import { Gesture, GestureDetector, GestureHandlerRootView } from 'react-native-gesture-handler';
import Animated, { clamp, FadeIn, ReduceMotion, useAnimatedStyle, useReducedMotion, useSharedValue, withTiming } from 'react-native-reanimated';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useRana } from '../lib/state';
import { colors, directionStyle, Icon, Label, Photo } from './ui';

function ZoomablePhoto({ value }: { value: string }) {
  const { width, height } = useWindowDimensions();
  const scale = useSharedValue(1);
  const initialScale = useSharedValue(1);
  const offsetX = useSharedValue(0);
  const offsetY = useSharedValue(0);
  const initialX = useSharedValue(0);
  const initialY = useSharedValue(0);
  const pinch = Gesture.Pinch()
    .onStart(() => { initialScale.value = scale.value; })
    .onUpdate(event => {
      scale.value = clamp(initialScale.value * event.scale, 0.7, 2.5);
      const extra = Math.max(0, scale.value - 1) / 2;
      offsetX.value = clamp(offsetX.value, -width * extra, width * extra);
      offsetY.value = clamp(offsetY.value, -height * extra, height * extra);
    });
  const pan = Gesture.Pan().maxPointers(1)
    .onStart(() => {
      initialX.value = offsetX.value;
      initialY.value = offsetY.value;
    })
    .onUpdate(event => {
      const extra = Math.max(0, scale.value - 1) / 2;
      offsetX.value = clamp(initialX.value + event.translationX, -width * extra, width * extra);
      offsetY.value = clamp(initialY.value + event.translationY, -height * extra, height * extra);
    });
  const doubleTap = Gesture.Tap().numberOfTaps(2).onEnd((_event, success) => {
    if (!success) return;
    scale.value = withTiming(scale.value > 1 ? 1 : 2);
    offsetX.value = withTiming(0);
    offsetY.value = withTiming(0);
  });
  const transform = useAnimatedStyle(() => ({
    transform: [{ translateX: offsetX.value }, { translateY: offsetY.value }, { scale: scale.value }],
  }));
  return <GestureDetector gesture={Gesture.Simultaneous(pinch, Gesture.Race(doubleTap, pan))} touchAction="none">
    <Animated.View style={[StyleSheet.absoluteFill, transform]}>
      <Animated.View style={StyleSheet.absoluteFill} entering={FadeIn.duration(220).reduceMotion(ReduceMotion.System)}>
        <Photo value={value} style={StyleSheet.absoluteFill} fit="contain" catalogMedia />
      </Animated.View>
    </Animated.View>
  </GestureDetector>;
}

export function ProductGallery({ photos, initialIndex, onClose }: { photos: string[]; initialIndex: number; onClose: () => void }) {
  const { rtl, t } = useRana();
  const reducedMotion = useReducedMotion();
  const [index, select] = useState(initialIndex);
  const previous = index > 0;
  const next = index < photos.length - 1;
  return <Modal animationType={reducedMotion ? 'none' : 'fade'} onRequestClose={onClose}>
    <GestureHandlerRootView style={gallery.root}>
      <SafeAreaView accessibilityViewIsModal style={[gallery.root, directionStyle(rtl ? 'rtl' : 'ltr')]}>
        <View style={gallery.content}>
          <ZoomablePhoto value={photos[index]} key={index} />
          <Pressable accessibilityRole="button" accessibilityLabel={t('close')} onPress={onClose} style={gallery.close}>
            <Label style={gallery.closeText}>{t('close')}</Label>
          </Pressable>
          {photos.length > 1 && <>
            <View pointerEvents="none" style={gallery.counter}>
              <Label accessibilityLiveRegion="polite" style={gallery.countText}>{index + 1} / {photos.length}</Label>
            </View>
            <Pressable accessibilityRole="button" accessibilityLabel={t('previous')} accessibilityState={{ disabled: !previous }}
              disabled={!previous} onPress={() => select(current => current - 1)} style={[gallery.arrow, gallery.previous]}>
              <Icon name={rtl ? 'chevron-forward' : 'chevron-back'} size={38} color={previous ? colors.white : '#FFFFFF80'} />
            </Pressable>
            <Pressable accessibilityRole="button" accessibilityLabel={t('next')} accessibilityState={{ disabled: !next }}
              disabled={!next} onPress={() => select(current => current + 1)} style={[gallery.arrow, gallery.next]}>
              <Icon name={rtl ? 'chevron-back' : 'chevron-forward'} size={38} color={next ? colors.white : '#FFFFFF80'} />
            </Pressable>
          </>}
        </View>
      </SafeAreaView>
    </GestureHandlerRootView>
  </Modal>;
}

const gallery = StyleSheet.create({
  root: { flex: 1, backgroundColor: '#000000' },
  content: { flex: 1, overflow: 'hidden', justifyContent: 'center' },
  close: { position: 'absolute', end: 20, top: 16, paddingVertical: 10, paddingHorizontal: 8 },
  closeText: { color: colors.white, fontSize: 18 },
  counter: { position: 'absolute', bottom: 20, alignSelf: 'center', backgroundColor: '#241E1BD9', borderRadius: 20, paddingHorizontal: 14, paddingVertical: 6 },
  countText: { color: colors.white, writingDirection: 'ltr' },
  arrow: { position: 'absolute', padding: 5, minHeight: 48, justifyContent: 'center', alignItems: 'center' },
  previous: { start: 0 },
  next: { end: 0 },
});

import { createContext, type ReactNode, useContext, useEffect, useState } from 'react';
import { StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import Animated, { cancelAnimation, Easing, type SharedValue, useAnimatedStyle, useReducedMotion, useSharedValue, withRepeat, withTiming } from 'react-native-reanimated';
import { useRana } from '../lib/state';
import { colors, directionStyle } from './ui';

const Sweep = createContext<SharedValue<number> | null>(null);
const bands = Array.from({ length: 13 }, (_, index) => Math.sin(index * Math.PI / 12) ** 2 * 0.86);

export function ShimmerGroup({ children, style }: { children: ReactNode; style?: StyleProp<ViewStyle> }) {
  const reducedMotion = useReducedMotion();
  const progress = useSharedValue(0);
  const { t } = useRana();
  useEffect(() => {
    if (reducedMotion) return;
    progress.set(withRepeat(withTiming(1, { duration: 1450, easing: Easing.linear }), -1));
    return () => cancelAnimation(progress);
  }, [progress, reducedMotion]);
  return <Sweep.Provider value={reducedMotion ? null : progress}>
    <View style={style} accessible aria-label={t('loading')} aria-busy>
      {children}
    </View>
  </Sweep.Provider>;
}

export function ShimmerBlock({ style }: { style?: StyleProp<ViewStyle> }) {
  const progress = useContext(Sweep);
  const [width, setWidth] = useState(0);
  const bandWidth = width * 0.75;
  const sweep = useAnimatedStyle(() => ({
    transform: [{ translateX: -bandWidth + (width + bandWidth) * (progress?.get() ?? 0) }],
  }));
  return <View style={[shimmer.block, style]} onLayout={progress ? event => setWidth(event.nativeEvent.layout.width) : undefined}>
    {progress && bandWidth > 0 && <Animated.View pointerEvents="none" style={[shimmer.sweep, { width: bandWidth }, sweep]}>
      {bands.map((opacity, index) => <View key={index} style={[shimmer.band, { opacity }]} />)}
    </Animated.View>}
  </View>;
}

const shimmer = StyleSheet.create({
  block: { ...directionStyle('ltr'), borderRadius: 10, backgroundColor: colors.paper, overflow: 'hidden' },
  sweep: { position: 'absolute', left: 0, top: 0, bottom: 0, flexDirection: 'row' },
  band: { flex: 1, backgroundColor: colors.white },
});

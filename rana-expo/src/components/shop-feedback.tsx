import { createContext, type ReactNode, useCallback, useContext, useEffect, useRef, useState } from 'react';
import { StyleSheet, View } from 'react-native';
import Animated, { FadeInUp, FadeOutDown, ReduceMotion } from 'react-native-reanimated';
import { colors, Icon, Label, RowView } from './ui';

const FeedbackContext = createContext<(message: string) => void>(() => undefined);

export function ShopFeedback({ children }: { children: ReactNode }) {
  const [message, setMessage] = useState('');
  const timer = useRef<ReturnType<typeof setTimeout> | undefined>(undefined);
  const show = useCallback((next: string) => {
    clearTimeout(timer.current);
    setMessage(next);
    timer.current = setTimeout(() => setMessage(''), 2000);
  }, []);

  useEffect(() => () => clearTimeout(timer.current), []);

  return <FeedbackContext.Provider value={show}>
    <View style={styles.container}>
      {children}
      {!!message && <View pointerEvents="none" style={styles.position}>
        <Animated.View entering={FadeInUp.duration(240).reduceMotion(ReduceMotion.System)}
          exiting={FadeOutDown.duration(180).reduceMotion(ReduceMotion.System)}>
          <View accessibilityRole="alert" accessibilityLiveRegion="polite" style={styles.toast}>
            <RowView><Icon name="information-circle-outline" size={18} color={colors.champagne} />
              <Label style={styles.message}>{message}</Label></RowView>
          </View>
        </Animated.View>
      </View>}
    </View>
  </FeedbackContext.Provider>;
}

export function useShopFeedback() {
  return useContext(FeedbackContext);
}

const styles = StyleSheet.create({
  container: { flex: 1 },
  position: { position: 'absolute', bottom: 86, width: '100%', alignItems: 'center', paddingHorizontal: 20, zIndex: 20 },
  toast: { backgroundColor: colors.espresso, borderRadius: 20, paddingHorizontal: 16, paddingVertical: 8 },
  message: { color: colors.white, flexShrink: 1, fontSize: 12 },
});

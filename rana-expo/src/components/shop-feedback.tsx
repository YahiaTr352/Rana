import { createContext, type ReactNode, useCallback, useContext, useEffect, useRef, useState } from 'react';
import { StyleSheet, View } from 'react-native';
import { Label } from './ui';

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
        <View accessibilityRole="alert" accessibilityLiveRegion="polite" style={styles.toast}>
          <Label style={styles.message}>{message}</Label>
        </View>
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
  toast: { backgroundColor: '#333333', borderRadius: 20, paddingHorizontal: 16, paddingVertical: 6 },
  message: { color: '#FFFFFF', textAlign: 'center', fontSize: 12 },
});

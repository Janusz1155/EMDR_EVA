# TODO - EMDR EVA

## 🚨 WAŻNE - Algorytm animacji lampy

### Problem:
**Algorytm animacji NIE zachowuje czasu cyklu** gdy skracamy drogę lampki przez `RANGE=`.

### Szczegóły:
- **`PER=1000`** - okres jest stały (1000ms = 1 sekunda)
- **`RANGE=`** - skraca tylko **drogę** lampki (szerokość skanowania)
- **Prędkość** - lampka porusza się z **tą samą prędkością** liniową
- **Czas cyklu** - **skraca się proporcjonalnie** do skróconej drogi

### Przykład:
- **RANGE=0** (70cm) → **Pełny cykl** = 1000ms
- **RANGE=7** (47.5cm) → **Skrócony cykl** = ~680ms  
- **RANGE=14** (25cm) → **Minimalny cykl** = ~357ms

### Wpływ na terapię EMDR:
⚠️ **Problem**: Szybsze cykle mogą wpływać na **efektywność terapeutyczną**
- Standardowe EMDR: 1-2 Hz (500-1000ms)
- Przy RANGE=14: ~2.8 Hz (357ms) - **za szybko!**

### Rozwiązania do implementacji:
1. **Dynamiczne PER** - dostosowywać okres do RANGE
2. **Stała prędkość** - zachować czas cyklu niezależnie od drogi
3. **Ostrzeżenie** - informować użytkownika o zmianie częstotliwości

### Priorytet: WYSOKI
**Wpływa na efektywność terapeutyczną EMDR!**

---
*Utworzono: $(date)*
*Status: Oczekuje implementacji* 
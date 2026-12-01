//+------------------------------------------------------------------+
//| Helper: Calculate Dynamic Fractals                               |
//+------------------------------------------------------------------+
void CalculateDynamicFractals(int i, const double &high[], const double &low[],
                              double &upBuf[], double &dnBuf[],
                              int barsLeft, int barsRight)
{
   // Sicherheitscheck: Negative Inputs verhindern
   if (barsLeft < 0)
      barsLeft = 0;
   if (barsRight < 0)
      barsRight = 0;

   // Wir berechnen das Fraktal für den Index 'fIdx', da wir 'BarsRight' in die Zukunft schauen müssen.
   // Wenn wir bei Kerze 'i' sind, ist das potenzielle Fraktal bei 'i - barsRight'.
   int fIdx = i - barsRight;

   // Sicherheitscheck: Genug Bars links vorhanden?
   if (fIdx < barsLeft)
      return;

   // Sicherheitscheck: Array-Grenzen prüfen (verhindert Crash)
   if (fIdx >= ArraySize(high) || fIdx < 0)
      return;

   // 1. Fractal UP (Highs)
   bool isFractalUp = true;
   double price_curr_up = high[fIdx];

   // Check Left
   for (int l = 1; l <= barsLeft; l++)
   {
      int idx = fIdx - l;
      if (idx < 0)
      {
         isFractalUp = false;
         break;
      }
      if (price_curr_up < high[idx])
      {
         isFractalUp = false;
         break;
      }
   }
   // Check Right (nur wenn links ok)
   if (isFractalUp)
   {
      for (int r = 1; r <= barsRight; r++)
      {
         int idx = fIdx + r;
         if (idx >= ArraySize(high))
         {
            isFractalUp = false;
            break;
         }
         // Dynamic Fractal Logik: rechts muss strikt kleiner sein
         if (price_curr_up <= high[idx])
         {
            isFractalUp = false;
            break;
         }
      }
   }
   upBuf[fIdx] = isFractalUp ? price_curr_up : EMPTY_VALUE;

   // 2. Fractal DOWN (Lows)
   bool isFractalDown = true;
   double price_curr_dn = low[fIdx];

   // Check Left
   for (int l = 1; l <= barsLeft; l++)
   {
      int idx = fIdx - l;
      if (idx < 0)
      {
         isFractalDown = false;
         break;
      }
      if (price_curr_dn > low[idx])
      {
         isFractalDown = false;
         break;
      }
   }
   // Check Right (nur wenn links ok)
   if (isFractalDown)
   {
      for (int r = 1; r <= barsRight; r++)
      {
         int idx = fIdx + r;
         if (idx >= ArraySize(low))
         {
            isFractalDown = false;
            break;
         }
         // Dynamic Fractal Logik: rechts muss strikt größer sein
         if (price_curr_dn >= low[idx])
         {
            isFractalDown = false;
            break;
         }
      }
   }
   dnBuf[fIdx] = isFractalDown ? price_curr_dn : EMPTY_VALUE;
}

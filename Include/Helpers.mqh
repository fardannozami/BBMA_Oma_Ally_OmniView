//+------------------------------------------------------------------+
//| Helper: BarsSinceBigBody with limit                              |
//+------------------------------------------------------------------+
int BarsSinceBigBody(int shift, const double &close[], const double &open[], const double &atr[], int limit)
{
   int count = 0;
   for (int j = shift - 1; j >= 0 && count < limit; j--)
   {
      bool bigBody = MathAbs(close[j] - open[j]) > 0.5 * atr[j];
      if (bigBody)
         return count;
      count++;
   }
   return 9999;
}

//+------------------------------------------------------------------+
//| BarsSinceTrend: prüft letzte Up/DownTrend-Bedingung              |
//| isDown = true → Downtrend, false → Uptrend                       |
//+------------------------------------------------------------------+
int BarsSinceTrend(int index, const double &high[], const double &low[], const double &ema[], bool isDown, int limit)
{
   int count = 0;
   for (int j = index - 1; j >= 1 && count < limit; j--)
   {
      bool cond = isDown
                      ? ((high[j] < ema[j]) && (high[j - 1] < ema[j - 1]))
                      : ((low[j] > ema[j]) && (low[j - 1] > ema[j - 1]));

      if (cond)
         return count;
      count++;
   }
   return 9999;
}

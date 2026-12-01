//+------------------------------------------------------------------+
//| Signals.mqh - Buffer copy and per-bar signal calculation         |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Copy data from indicator handles                                 |
//+------------------------------------------------------------------+
bool CopyIndicatorBuffers(int to_copy)
{
   //--- try to copy
   if (CopyBuffer(handleBands, BASE_LINE, 0, to_copy, MiddleBuffer) <= 0)
      return (false);
   if (CopyBuffer(handleBands, UPPER_BAND, 0, to_copy, UpperBand) <= 0)
      return (false);
   if (CopyBuffer(handleBands, LOWER_BAND, 0, to_copy, LowerBand) <= 0)
      return (false);
   if (CopyBuffer(handleEMA50, 0, 0, to_copy, EMA50) <= 0)
      return (false);
   if (CopyBuffer(handleMAhi10, 0, 0, to_copy, mahi10) <= 0)
      return (false);
   if (CopyBuffer(handleMAhi5, 0, 0, to_copy, mahi5) <= 0)
      return (false);
   if (CopyBuffer(handleMAlo10, 0, 0, to_copy, malo10) <= 0)
      return (false);
   if (CopyBuffer(handleMAlo5, 0, 0, to_copy, malo5) <= 0)
      return (false);
   if (CopyBuffer(handleMAhi5, 0, 0, to_copy, maHighFill1) <= 0)
      return (false);
   if (CopyBuffer(handleMAhi10, 0, 0, to_copy, maHighFill2) <= 0)
      return (false);
   if (CopyBuffer(handleMAlo5, 0, 0, to_copy, maLowFill1) <= 0)
      return (false);
   if (CopyBuffer(handleMAlo10, 0, 0, to_copy, maLowFill2) <= 0)
      return (false);
   if (CopyBuffer(atrHandle, 0, 0, to_copy, atrBuffer) <= 0)
      return (false);

   return (true);
}

//+------------------------------------------------------------------+
//| Clean up signal arrays                                           |
//+------------------------------------------------------------------+
void ResetSignalBuffers()
{
   ArrayInitialize(csak_sell, EMPTY_VALUE);
   ArrayInitialize(csak_buy, EMPTY_VALUE);
   ArrayInitialize(ext_sell, EMPTY_VALUE);
   ArrayInitialize(ext_buy, EMPTY_VALUE);
   ArrayInitialize(mmt_sell, EMPTY_VALUE);
   ArrayInitialize(mmt_buy, EMPTY_VALUE);
   ArrayInitialize(ret_sell, EMPTY_VALUE);
   ArrayInitialize(ret_buy, EMPTY_VALUE);
   ArrayInitialize(ZeroLoss, EMPTY_VALUE);
   ArrayInitialize(tpw_sell, EMPTY_VALUE);
   ArrayInitialize(tpw_buy, EMPTY_VALUE);
   ArrayInitialize(rejectedEMA50_sell, EMPTY_VALUE);
   ArrayInitialize(rejectedEMA50_buy, EMPTY_VALUE);
   ArrayInitialize(GAPBBtoEMA50_sell, EMPTY_VALUE);
   ArrayInitialize(GAPBBtoEMA50_buy, EMPTY_VALUE);
   ArrayInitialize(csak2_sell, EMPTY_VALUE);
   ArrayInitialize(csak2_buy, EMPTY_VALUE);
   ArrayInitialize(CrossEMA50mBB_sell, EMPTY_VALUE);
   ArrayInitialize(CrossEMA50mBB_buy, EMPTY_VALUE);
   ArrayInitialize(MHV_sell, EMPTY_VALUE);
   ArrayInitialize(MHV_buy, EMPTY_VALUE);
   ArrayInitialize(ext_RejectBBUP, EMPTY_VALUE);
   ArrayInitialize(ext_RejectBBDOWN, EMPTY_VALUE);
   ArrayInitialize(csaa_sell, EMPTY_VALUE);
   ArrayInitialize(csaa_buy, EMPTY_VALUE);
    ArrayInitialize(csaa_buy, EMPTY_VALUE);
   ArrayInitialize(EMA50outsideBB, EMPTY_VALUE);
   // Initialisiere Fractal Buffer, da wir sie jetzt selbst berechnen
   ArrayInitialize(FractalUpBuffer, EMPTY_VALUE);
   ArrayInitialize(FractalDownBuffer, EMPTY_VALUE);
}

//+------------------------------------------------------------------+
//| Calculate all signals for bar i                                  |
//+------------------------------------------------------------------+
void CalculateSignals(const int i,
                      const double &open[],
                      const double &high[],
                      const double &low[],
                      const double &close[])
{
   //--- Anzahl der Werte des Indikators iBands zu kopieren
   int BBmCross, ema50Cross;

   // --- NEU: Dynamischer Abstand basierend auf ATR ---
   double gap = 0;
   

   // Da wir jetzt erst ab Kerze 50 starten, ist der ATR-Wert hier sicher vorhanden.
   if (atrBuffer[i] != 0 && atrBuffer[i] != EMPTY_VALUE)
   {
      gap = atrBuffer[i] * 0.20; // 20% der ATR
   }
   // Startpositionen für den Stapel
   double currentSellPos = high[i] + (gap / 2); // Stapelt nach oben
   double currentBuyPos = low[i] - (gap / 2);   // Stapelt nach unten
   // --------------------------------------------------

   // --- FRACTAL BERECHNUNG (Ausgelagert) ---
   CalculateDynamicFractals(i, high, low, FractalUpBuffer, FractalDownBuffer, InpFractalBarsLeft, InpFractalBarsRight);
   // ----------------------------------------

   csak_sell[i] = EMPTY_VALUE;
   csak_buy[i] = EMPTY_VALUE;
   csak2_sell[i] = EMPTY_VALUE;
   csak2_buy[i] = EMPTY_VALUE;
   ext_sell[i] = EMPTY_VALUE;
   ext_buy[i] = EMPTY_VALUE;
   mmt_buy[i] = EMPTY_VALUE;
   mmt_sell[i] = EMPTY_VALUE;
   ret_buy[i] = EMPTY_VALUE;
   ret_sell[i] = EMPTY_VALUE;
   tpw_sell[i] = EMPTY_VALUE;
   tpw_buy[i] = EMPTY_VALUE;
   rejectedEMA50_sell[i] = EMPTY_VALUE;
   rejectedEMA50_buy[i] = EMPTY_VALUE;
   MHV_sell[i] = EMPTY_VALUE;
   MHV_buy[i] = EMPTY_VALUE;
   GAPBBtoEMA50_sell[i] = EMPTY_VALUE;
   GAPBBtoEMA50_buy[i] = EMPTY_VALUE;
   CrossEMA50mBB_sell[i] = EMPTY_VALUE;
   CrossEMA50mBB_buy[i] = EMPTY_VALUE;
   ext_RejectBBUP[i] = EMPTY_VALUE;
   ext_RejectBBDOWN[i] = EMPTY_VALUE;
   csaa_sell[i] = EMPTY_VALUE;
   csaa_buy[i] = EMPTY_VALUE;
   EMA50outsideBB[i] = EMPTY_VALUE;
   ZeroLoss[i] = EMPTY_VALUE;
  
   // MiddleBuffer Color Logic
   MiddleBufferColors[i] = 0; // standart

   // EMA50 above MiddleBuffer and MAH and MAL below MiddleBuffer → Red Zone
   if (EMA50[i] >= MiddleBuffer[i] && mahi10[i] <= MiddleBuffer[i] && mahi5[i] <= MiddleBuffer[i] && malo10[i] <= MiddleBuffer[i] && malo5[i] <= MiddleBuffer[i])
   {
      MiddleBufferColors[i] = 1;
      ZeroLoss[i] = -1;
   }

   // EMA50 below MiddleBuffer and MAH and MAL above MiddleBuffer → Green Zone
   if (EMA50[i] <= MiddleBuffer[i] && mahi10[i] >= MiddleBuffer[i] && mahi5[i] >= MiddleBuffer[i] && malo10[i] >= MiddleBuffer[i] && malo5[i] >= MiddleBuffer[i])
   {
      MiddleBufferColors[i] = 2;
      ZeroLoss[i] = 1;
   }

   if (EMA50[i] > UpperBand[i])
      EMA50outsideBB[i] = 1; // EMA50 über UpperBand
   if (EMA50[i] < LowerBand[i])
      EMA50outsideBB[i] = -1; // EMA50 unter LowerBand

   // EMA50 Color Logic
   if (EMA50[i] > UpperBand[i] || EMA50[i] < LowerBand[i])
      EMA50Colors[i] = 1; // Gold
   else
      EMA50Colors[i] = 0; // LimeGreen

   BBmCross = 0;
   ema50Cross = 0;

   // last_BBmCross
   if (close[i - 1] < MiddleBuffer[i - 1] && close[i] > MiddleBuffer[i])
   {
      BBmCross = 1;
   }
   if (close[i - 1] > MiddleBuffer[i - 1] && close[i] < MiddleBuffer[i])
   {
      BBmCross = -1;
   }

   // last_ema50Cross
   if (close[i - 1] < EMA50[i - 1] && close[i] > EMA50[i])
   {
      ema50Cross = 1;
   }
   if (close[i - 1] > EMA50[i - 1] && close[i] < EMA50[i])
   {
      ema50Cross = -1;
   }

   // CSAA Signal
   if (malo10[i] > MiddleBuffer[i] && malo5[i] > MiddleBuffer[i] && open[i] > close[i] && close[i] < malo10[i] && close[i] < malo5[i] && close[i] > MiddleBuffer[i])
   {
      csaa_sell[i] = currentSellPos;
      currentSellPos += gap;
   }
   if (mahi10[i] < MiddleBuffer[i] && mahi5[i] < MiddleBuffer[i] && open[i] < close[i] && close[i] > mahi10[i] && close[i] > mahi5[i] && close[i] < MiddleBuffer[i])
   {
      csaa_buy[i] = currentBuyPos;
      currentBuyPos -= gap;
   }

   // MasterSig
   if ((BBmCross == -1 && close[i] < EMA50[i]) || (ema50Cross == -1 && close[i] < MiddleBuffer[i]))
   {
      CrossEMA50mBB_sell[i] = currentBuyPos;
      currentBuyPos -= gap;
   }
   if ((BBmCross == 1 && close[i] > EMA50[i]) || (ema50Cross == 1 && close[i] > MiddleBuffer[i]))
   {
      CrossEMA50mBB_buy[i] = currentSellPos;
      currentSellPos += gap;
   }

   // CSAK Signal
   if (open[i] > MiddleBuffer[i] && close[i] < MiddleBuffer[i] && close[i] < malo5[i] && close[i] < malo10[i])
   {
      csak_sell[i] = currentSellPos;
      currentSellPos += gap;
   }
   if (open[i - 1] > MiddleBuffer[i - 1] && close[i - 1] > MiddleBuffer[i - 1] && close[i] < MiddleBuffer[i] && open[i] < MiddleBuffer[i] && close[i] < malo5[i] && close[i] < malo10[i])
   {
      csak_sell[i] = currentSellPos;
      currentSellPos += gap;
   }

   if (open[i] < MiddleBuffer[i] && close[i] > MiddleBuffer[i] && close[i] > mahi5[i] && close[i] > mahi10[i])
   {
      csak_buy[i] = currentBuyPos;
      currentBuyPos -= gap;
   }
   if (open[i - 1] < MiddleBuffer[i - 1] && close[i - 1] < MiddleBuffer[i - 1] && close[i] > MiddleBuffer[i] && open[i] > MiddleBuffer[i] && close[i] > mahi5[i] && close[i] > mahi10[i])
   {
      csak_buy[i] = currentBuyPos;
      currentBuyPos -= gap;
   }

   // CSAK2 Signal
   if (open[i] < MiddleBuffer[i] && close[i] < MiddleBuffer[i] && close[i] < malo5[i] && close[i] < malo10[i] && close[i] > LowerBand[i] && csak_sell[i] == EMPTY_VALUE)
   {
      csak2_sell[i] = currentSellPos;
      currentSellPos += gap;
   }
   if (open[i] > MiddleBuffer[i] && close[i] > MiddleBuffer[i] && close[i] > mahi5[i] && close[i] > mahi10[i] && close[i] < UpperBand[i] && csak_buy[i] == EMPTY_VALUE)
   {
      csak2_buy[i] = currentBuyPos;
      currentBuyPos -= gap;
   }

   // Extrem Signal
   if ((mahi5[i] >= UpperBand[i] || mahi5[i - 1] >= UpperBand[i - 1] || mahi5[i - 2] >= UpperBand[i - 2]) && (close[i] < open[i] || close[i - 1] < open[i - 1]) && ((high[i] >= UpperBand[i] && close[i] < UpperBand[i]) || (high[i - 1] >= UpperBand[i] && close[i] < UpperBand[i]) || (open[i] <= UpperBand[i] && close[i - 1] >= UpperBand[i - 1])) && ext_sell[i - 1] == EMPTY_VALUE && ext_sell[i - 2] == EMPTY_VALUE)
   {
      ext_sell[i] = currentSellPos;
      currentSellPos += gap;
   }

   if ((malo5[i] <= LowerBand[i] || malo5[i - 1] <= LowerBand[i - 1] || malo5[i - 2] <= LowerBand[i - 2]) && (close[i] > open[i] || close[i - 1] > open[i - 1]) && ((low[i] <= LowerBand[i] && close[i] > LowerBand[i]) || (low[i - 1] <= LowerBand[i - 1] && close[i] > LowerBand[i]) || (open[i] >= LowerBand[i] && close[i - 1] <= LowerBand[i - 1])) && ext_buy[i - 1] == EMPTY_VALUE && ext_buy[i - 2] == EMPTY_VALUE)
   {
      ext_buy[i] = currentBuyPos;
      currentBuyPos -= gap;
   }

   if (ext_sell[i - 1] != EMPTY_VALUE)
   {
      tpwsell = 1;
      tpwbuy = 0;
   }

   if (ext_buy[i - 1] != EMPTY_VALUE)
   {
      tpwbuy = 1;
      tpwsell = 0;
   }

   // TPW Signal
   if (tpwsell == 1 && (low[i] <= malo5[i] || low[i] <= malo10[i]))
   {
      tpw_sell[i] = currentBuyPos;
      currentBuyPos -= gap;
      tpwsell = 2;
   }
   if (tpwbuy == 1 && (high[i] >= mahi5[i] || high[i] >= mahi10[i]))
   {
      tpw_buy[i] = currentSellPos;
      currentSellPos += gap;
      tpwbuy = 2;
   }

   // --- MHV Logic mit Rückwärts-Check für Stacking ---

   // 1. Gap für die vorherige Kerze (i-1) berechnen
   double gap_prev = 50 * Point();
   if (atrBuffer[i - 1] != 0 && atrBuffer[i - 1] != EMPTY_VALUE)
      gap_prev = atrBuffer[i - 1] * 0.20;

   // MHV Buy (wird unten gezeichnet)
   if (tpwbuy >= 2 && FractalDownBuffer[i - 1] != EMPTY_VALUE && tpw_buy[i] == EMPTY_VALUE && tpw_buy[i - 1] == EMPTY_VALUE && mmt_sell[i] == EMPTY_VALUE && mmt_sell[i - 1] == EMPTY_VALUE && low[i - 1] < MiddleBuffer[i - 1])
   {
      double pos = low[i - 1]; // Startposition am Low von i-1

      // Prüfe alle Buffer, die auf i-1 UNTEN (Buy-Seite) gezeichnet wurden
      // Dazu gehören: Buy-Signale UND tpw_sell/mmt_sell (die unten gezeichnet werden)
      double vals[] = {csak_buy[i - 1], csaa_buy[i - 1], CrossEMA50mBB_buy[i - 1], csak2_buy[i - 1], ext_buy[i - 1], tpw_sell[i - 1], mmt_sell[i - 1], ret_buy[i - 1], rejectedEMA50_buy[i - 1], GAPBBtoEMA50_buy[i - 1], CrossEMA50mBB_sell[i - 1]};

      for (int k = 0; k < ArraySize(vals); k++)
      {
         // Wenn dort schon ein Pfeil ist, schieben wir unsere Position weiter nach unten
         if (vals[k] != EMPTY_VALUE && vals[k] <= pos)
         {
            pos = vals[k] - gap_prev;
         }
      }
      MHV_buy[i - 1] = pos;
      tpwbuy = 3;
   }

   // MHV Sell (wird oben gezeichnet)
   if (tpwsell >= 2 && FractalUpBuffer[i - 1] != EMPTY_VALUE && tpw_sell[i] == EMPTY_VALUE && tpw_sell[i - 1] == EMPTY_VALUE && mmt_buy[i] == EMPTY_VALUE && mmt_buy[i - 1] == EMPTY_VALUE && high[i - 1] > MiddleBuffer[i - 1])
   {
      double pos = high[i - 1]; // Startposition am High von i-1

      // Prüfe alle Buffer, die auf i-1 OBEN (Sell-Seite) gezeichnet wurden
      // Dazu gehören: Sell-Signale UND tpw_buy/mmt_buy (die oben gezeichnet werden)
      double vals[] = {csak_sell[i - 1], csaa_sell[i - 1], CrossEMA50mBB_sell[i - 1], csak2_sell[i - 1], ext_sell[i - 1], tpw_buy[i - 1], mmt_buy[i - 1], ret_sell[i - 1], rejectedEMA50_sell[i - 1], GAPBBtoEMA50_sell[i - 1], CrossEMA50mBB_buy[i - 1]};

      for (int k = 0; k < ArraySize(vals); k++)
      {
         // Wenn dort schon ein Pfeil ist, schieben wir unsere Position weiter nach oben
         if (vals[k] != EMPTY_VALUE && vals[k] >= pos)
         {
            pos = vals[k] + gap_prev;
         }
      }
      MHV_sell[i - 1] = pos;
      tpwsell = 3;
   }

   if (tpwbuy >= 2 && high[i - 1] > UpperBand[i - 1])
      tpwbuy = 0;
   // if (tpwsell >= 2 && low[i - 1] < LowerBand[i - 1])
   //  tpwsell = 0;

   // Momentum Signal
   if (close[i] >= UpperBand[i] && ext_sell[i] == EMPTY_VALUE)
   {
      mmt_buy[i] = currentSellPos;
      currentSellPos += gap;
   }
   if (close[i] <= LowerBand[i] && ext_buy[i] == EMPTY_VALUE)
   {
      mmt_sell[i] = currentBuyPos;
      currentBuyPos -= gap;
   }

   // Rentry Signal Tradingview-version
   // if( (high[i]>=mahi5[i]||high[i]>=mahi10[i]) &&  close[i]<=mahi5[i] && close[i]<=mahi10[i] && close[i]<=MiddleBuffer[i] && (mahi5[i] <=MiddleBuffer[i]||mahi10[i] <=MiddleBuffer[i])  ) ret_sell[i]=high[i];
   // if( (low[i]<=malo5[i]||low[i]<=malo10[i]) &&  close[i]>=malo5[i] && close[i]>=malo10[i] && close[i]>=MiddleBuffer[i] && (malo5[i] >= MiddleBuffer[i]||malo10[i] >= MiddleBuffer[i])  ) ret_buy[i]=low[i];

   // Reentry 2 Signal AllBBMA-version
   if ((high[i] >= mahi5[i] || high[i] >= mahi10[i]) && (close[i] <= mahi5[i] || close[i] <= mahi10[i]) && close[i] <= MiddleBuffer[i])
   {
      ret_sell[i] = currentSellPos;
      currentSellPos += gap;
   }
   if ((low[i] <= malo5[i] || low[i] <= malo10[i]) && (close[i] >= malo5[i] || close[i] >= malo10[i]) && close[i] >= MiddleBuffer[i])
   {
      ret_buy[i] = currentBuyPos;
      currentBuyPos -= gap;
   }

   // rejectedEMA50
   bool upTrend = (low[i] > EMA50[i]) && (low[i - 1] > EMA50[i - 1]);
   bool downTrend = (high[i] < EMA50[i]) && (high[i - 1] < EMA50[i - 1]);
   bool bigBody = MathAbs(close[i] - open[i]) > 0.5 * atrBuffer[i];
   
   // Optimization: Pass limits to avoid scanning full history
   int sinceBigBody = BarsSinceBigBody(i, close, open, atrBuffer, 6);
   int sinceDownTrend = BarsSinceTrend(i, high, low, EMA50, true, 4);
   int sinceUpTrend = BarsSinceTrend(i, high, low, EMA50, false, 4);

   bool RejSell = (high[i] > EMA50[i]) && (close[i] < EMA50[i]) //&& (close[i] < open[i])
                  && (sinceDownTrend < 4) && (sinceBigBody < 6);

   bool RejBuy = (low[i] < EMA50[i]) && (close[i] > EMA50[i]) //&& (close[i] > open[i])
                 && (sinceUpTrend < 4) && (sinceBigBody < 6);

   if (RejBuy)
   {
      rejectedEMA50_buy[i] = currentBuyPos;
      currentBuyPos -= gap;
   }
   if (RejSell)
   {
      rejectedEMA50_sell[i] = currentSellPos;
      currentSellPos += gap;
   }

   // GAPBBtoEMA50
   if ((EMA50[i - 1] > UpperBand[i - 1] || EMA50[i - 2] > UpperBand[i - 2] || EMA50[i - 3] > UpperBand[i - 3] || EMA50[i] > UpperBand[i]) &&
       (close[i] < open[i] && close[i] < UpperBand[i]) &&
       (high[i] >= UpperBand[i] || high[i - 1] >= UpperBand[i - 1] || high[i - 2] >= UpperBand[i - 2]))
   {
      GAPBBtoEMA50_sell[i] = currentSellPos;
      currentSellPos += gap;
   }

   if ((EMA50[i - 1] < LowerBand[i - 1] || EMA50[i - 2] < LowerBand[i - 2] || EMA50[i - 3] < LowerBand[i - 3] || EMA50[i] < LowerBand[i]) &&
       (close[i] > open[i] && close[i] > LowerBand[i]) &&
       (low[i] <= LowerBand[i] || low[i - 1] <= LowerBand[i - 1] || low[i - 2] <= LowerBand[i - 2]))
   {
      GAPBBtoEMA50_buy[i] = currentBuyPos;
      currentBuyPos -= gap;
   }

   // RejectBBDOWN & UP
   if ((high[i] > UpperBand[i]) && close[i] < UpperBand[i] && open[i] < UpperBand[i])
      ext_RejectBBUP[i] = UpperBand[i];
   // RejectBBDOWN & UP
   if ((low[i] < LowerBand[i]) && close[i] > LowerBand[i] && open[i] > LowerBand[i])
      ext_RejectBBDOWN[i] = LowerBand[i];
}

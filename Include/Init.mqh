//+------------------------------------------------------------------+
//| Init.mqh - Plot settings, handles and buffer binding             |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Plot arrow settings                                              |
//+------------------------------------------------------------------+
void SetupPlots()
{
   //--- settings Bollinger Bands
   PlotIndexSetInteger(2, PLOT_SHIFT, InpBandsShift);
   PlotIndexSetInteger(3, PLOT_SHIFT, InpBandsShift);
   PlotIndexSetInteger(4, PLOT_SHIFT, InpBandsShift);

   //--- settings CSAK-Sell signals
   PlotIndexSetInteger(10, PLOT_ARROW, 242);

   //--- settings CSAK-Buy signals
   PlotIndexSetInteger(11, PLOT_ARROW, 241);

   //--- settings Extrem-Sell signals
   PlotIndexSetInteger(12, PLOT_ARROW, 174);

   //--- settings Extrem-Buy signals
   PlotIndexSetInteger(13, PLOT_ARROW, 174);

   //--- settings Momentum-Sell signals
   PlotIndexSetInteger(14, PLOT_ARROW, 234);

   //--- settings Momentum-Buy signals
   PlotIndexSetInteger(15, PLOT_ARROW, 233);

   //--- settings Reentry-Sell signals
   PlotIndexSetInteger(16, PLOT_ARROW, 198);

   //--- settings Reentry-Buy signals
   PlotIndexSetInteger(17, PLOT_ARROW, 196);

   //--- settings TPW-Sell signals
   PlotIndexSetInteger(19, PLOT_ARROW, 176);

   //--- settings TPW-Buy signals
   PlotIndexSetInteger(20, PLOT_ARROW, 176);

   //--- settings RejectionEMA50-Sell signals
   PlotIndexSetInteger(21, PLOT_ARROW, 244);

   //--- settings RejectionEMA50-Buy signals
   PlotIndexSetInteger(22, PLOT_ARROW, 244);

   //--- settings GAPBBtoEMA50-Sell signals
   PlotIndexSetInteger(23, PLOT_ARROW, 83);

   //--- settings GAPBBtoEMA50-Buy signals
   PlotIndexSetInteger(24, PLOT_ARROW, 83);

   //--- settings Csak2-Sell signals
   PlotIndexSetInteger(25, PLOT_ARROW, 242);

   //--- settings Csak2-Buy signals
   PlotIndexSetInteger(26, PLOT_ARROW, 241);

   //--- settings CrossEMA50mBB-Sell signals
   PlotIndexSetInteger(27, PLOT_ARROW, 172);

   //--- settings CrossEMA50mBB-Buy signals
   PlotIndexSetInteger(28, PLOT_ARROW, 172);

   //--- settings MHV-Sell signals
   PlotIndexSetInteger(29, PLOT_ARROW, 217);

   //--- settings MHV-Buy signals
   PlotIndexSetInteger(30, PLOT_ARROW, 218);

   //--- settings Wick touch Upper BB
   PlotIndexSetInteger(31, PLOT_ARROW, 159);

   //--- settings Wick touch Lower BB
   PlotIndexSetInteger(32, PLOT_ARROW, 159);

   //--- settings CSAA-Sell
   PlotIndexSetInteger(33, PLOT_ARROW, 226);

   //--- settings CSAA-Buy
   PlotIndexSetInteger(34, PLOT_ARROW, 225);

   //--- signal visibility
   SetSignalVisible(10, 11, InpShowCSAK);
   SetSignalVisible(25, 26, InpShowCSAK2);
   SetSignalVisible(33, 34, InpShowCSAA);
   SetSignalVisible(12, 13, InpShowExtreme);
   SetSignalVisible(14, 15, InpShowMomentum);
   SetSignalVisible(16, 17, InpShowReentry);
   SetSignalVisible(19, 20, InpShowTPW);
   SetSignalVisible(29, 30, InpShowMHV);
   SetSignalVisible(21, 22, InpShowRejectionEMA50);
   SetSignalVisible(23, 24, InpShowGAPRejection);
   SetSignalVisible(27, 28, InpShowCrossEMA50mBB);
   SetSignalVisible(31, 32, InpShowWickTouchBB);
}

//+------------------------------------------------------------------+
//| Hide sell/buy plot pair (Berechnung bleibt aktiv)                |
//+------------------------------------------------------------------+
void SetSignalVisible(int sellPlot, int buyPlot, bool show)
{
   if (show)
      return;

   PlotIndexSetInteger(sellPlot, PLOT_DRAW_TYPE, DRAW_NONE);
   PlotIndexSetInteger(buyPlot, PLOT_DRAW_TYPE, DRAW_NONE);
}

//+------------------------------------------------------------------+
//| Create indicator handles                                         |
//+------------------------------------------------------------------+
bool CreateHandles()
{
   // IndicatorSetInteger(INDICATOR_DIGITS, Digits() + 1);
   handleBands = iBands(_Symbol, PERIOD_CURRENT, InpBandsPeriod, InpBandsShift, InpBandsDeviations, PRICE_CLOSE);
   handleEMA50 = iMA(_Symbol, PERIOD_CURRENT, InpEMA50Period, 0, MODE_EMA, PRICE_CLOSE);

   handleMAhi5 = iMA(_Symbol, PERIOD_CURRENT, InpMahi5Period, 0, MODE_LWMA, PRICE_HIGH);
   handleMAhi10 = iMA(_Symbol, PERIOD_CURRENT, InpMahi10Period, 0, MODE_LWMA, PRICE_HIGH);

   handleMAlo5 = iMA(_Symbol, PERIOD_CURRENT, InpMalo5Period, 0, MODE_LWMA, PRICE_LOW);
   handleMAlo10 = iMA(_Symbol, PERIOD_CURRENT, InpMalo10Period, 0, MODE_LWMA, PRICE_LOW);

   handleMAhi5H4 = iMA(_Symbol, PERIOD_H4, InpMahi5Period, 0, MODE_LWMA, PRICE_HIGH);
   handleMAhi10H4 = iMA(_Symbol, PERIOD_H4, InpMahi10Period, 0, MODE_LWMA, PRICE_HIGH);

   handleMAlo5H4 = iMA(_Symbol, PERIOD_H4, InpMalo5Period, 0, MODE_LWMA, PRICE_LOW);
   handleMAlo10H4 = iMA(_Symbol, PERIOD_H4, InpMalo10Period, 0, MODE_LWMA, PRICE_LOW);

   atrHandle = iATR(_Symbol, PERIOD_CURRENT, 14);

   if (handleBands < 0 || handleEMA50 < 0 || handleMAhi5 < 0 || handleMAhi10 < 0 ||
       handleMAlo5 < 0 || handleMAlo10 < 0 || handleMAhi5H4 < 0 || handleMAhi10H4 < 0 ||
       handleMAlo5H4 < 0 || handleMAlo10H4 < 0 || atrHandle < 0)

   {
      return (false);
   }

   return (true);
}

//+------------------------------------------------------------------+
//| Bind indicator buffers                                           |
//+------------------------------------------------------------------+
void BindBuffers()
{
   //--- define buffers
   SetIndexBuffer(0, maHighFill1, INDICATOR_CALCULATIONS);
   SetIndexBuffer(1, maHighFill2, INDICATOR_CALCULATIONS);
   SetIndexBuffer(2, maLowFill1, INDICATOR_CALCULATIONS);
   SetIndexBuffer(3, maLowFill2, INDICATOR_CALCULATIONS);

   SetIndexBuffer(4, MiddleBuffer, INDICATOR_DATA);
   SetIndexBuffer(5, MiddleBufferColors, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(6, UpperBand, INDICATOR_DATA);
   SetIndexBuffer(7, LowerBand, INDICATOR_DATA);

   SetIndexBuffer(8, mahi5, INDICATOR_DATA);
   SetIndexBuffer(9, mahi10, INDICATOR_DATA);
   SetIndexBuffer(10, malo5, INDICATOR_DATA);
   SetIndexBuffer(11, malo10, INDICATOR_DATA);
   SetIndexBuffer(12, EMA50, INDICATOR_DATA);
   SetIndexBuffer(13, EMA50Colors, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(14, csak_sell, INDICATOR_DATA);
   SetIndexBuffer(15, csak_buy, INDICATOR_DATA);
   SetIndexBuffer(16, ext_sell, INDICATOR_DATA);
   SetIndexBuffer(17, ext_buy, INDICATOR_DATA);
   SetIndexBuffer(18, mmt_sell, INDICATOR_DATA);
   SetIndexBuffer(19, mmt_buy, INDICATOR_DATA);
   SetIndexBuffer(20, ret_sell, INDICATOR_DATA);
   SetIndexBuffer(21, ret_buy, INDICATOR_DATA);
   SetIndexBuffer(22, ZeroLoss, INDICATOR_DATA);
   SetIndexBuffer(23, tpw_sell, INDICATOR_DATA);
   SetIndexBuffer(24, tpw_buy, INDICATOR_DATA);
   SetIndexBuffer(25, rejectedEMA50_sell, INDICATOR_DATA);
   SetIndexBuffer(26, rejectedEMA50_buy, INDICATOR_DATA);
   SetIndexBuffer(27, GAPBBtoEMA50_sell, INDICATOR_DATA);
   SetIndexBuffer(28, GAPBBtoEMA50_buy, INDICATOR_DATA);
   SetIndexBuffer(29, csak2_sell, INDICATOR_DATA);
   SetIndexBuffer(30, csak2_buy, INDICATOR_DATA);
   SetIndexBuffer(31, CrossEMA50mBB_sell, INDICATOR_DATA);
   SetIndexBuffer(32, CrossEMA50mBB_buy, INDICATOR_DATA);
   SetIndexBuffer(33, MHV_sell, INDICATOR_DATA);
   SetIndexBuffer(34, MHV_buy, INDICATOR_DATA);

   SetIndexBuffer(35, ext_RejectBBUP, INDICATOR_DATA);
   SetIndexBuffer(36, ext_RejectBBDOWN, INDICATOR_DATA);

   SetIndexBuffer(37, csaa_sell, INDICATOR_DATA);
   SetIndexBuffer(38, csaa_buy, INDICATOR_DATA);

   SetIndexBuffer(39, EMA50outsideBB, INDICATOR_DATA);

   SetIndexBuffer(40, FractalUpBuffer, INDICATOR_CALCULATIONS);
   SetIndexBuffer(41, FractalDownBuffer, INDICATOR_CALCULATIONS);
   SetIndexBuffer(42, atrBuffer, INDICATOR_CALCULATIONS);

}

//+------------------------------------------------------------------+
//| Release indicator handles                                        |
//+------------------------------------------------------------------+
void ReleaseHandles()
{
   IndicatorRelease(handleBands);
   IndicatorRelease(handleEMA50);
   IndicatorRelease(handleMAhi10);
   IndicatorRelease(handleMAhi5);
   IndicatorRelease(handleMAlo10);
   IndicatorRelease(handleMAlo5);
   IndicatorRelease(handleMAhi5H4);
   IndicatorRelease(handleMAhi10H4);
   IndicatorRelease(handleMAlo5H4);
   IndicatorRelease(handleMAlo10H4);
   IndicatorRelease(atrHandle);
   
}

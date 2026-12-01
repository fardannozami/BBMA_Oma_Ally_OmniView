//+------------------------------------------------------------------+
//|                                       BBMA Oma Ally OmniView.mq5 |
//|     Copyright 2026, MetaQuotes Ltd. Alexander Piechotta (FinGeR) |
//+------------------------------------------------------------------+
#property copyright "Alexander Piechotta (FinGeR)"
#property link "https://www.mql5.com/de/users/alepie"
#property description "BBMA Oma Ally OmniView"
#property description "It's like a bird's-eye view for BBMA Oma Ally fans."
#property description "Just drag it onto the chart and you'll get all the BBMA signals running on the chart."
#property version "1.02"

/*
//+------------------------------------------------------------------+
//| ÄNDERUNGSHISTORIE (CHANGELOG)                                    |
//+------------------------------------------------------------------+
   v1.00 (2025-12-01):
   - Erstveröffentlichung des Indikators.
   
   v1.01 (2026-01-01):
   - Code-Optimierung für MT5 Build 4000+.
   - Fehler bei der Signalberechnung (CSAK Buy) behoben.
   - Hinzufügen der OmniView-Visualisierung.

   v1.02 (2026-04-01):
   - Buffer EMA50 outside Bollinger Bands hinzugefügt.
   
//+------------------------------------------------------------------+
//| FAIRNESS-REGELN & NUTZUNGSBEDINGUNGEN                            |
//+------------------------------------------------------------------+
   1. Dieser Code ist Open Source für Lernzwecke und Verbesserungen.
   2. Bei Weitergabe oder Modifikation muss dieser Header (einschließlich
      der Urheberrechtsangaben) erhalten bleiben.
   3. Eine kommerzielle Nutzung ohne Rücksprache ist nicht gestattet.
//+------------------------------------------------------------------+
*/

#property indicator_chart_window
#property indicator_buffers 44
#property indicator_plots 36

#property indicator_label1 "MAHigh5Fill; MAHigh10Fill"
#property indicator_type1 DRAW_FILLING
#property indicator_color1 clrDarkSlateGray, 139
#property indicator_width1 1

#property indicator_label2 "MALow5Fill; MALow10Fill"
#property indicator_type2 DRAW_FILLING
#property indicator_color2 clrDarkSlateGray, 139
#property indicator_width2 1

#property indicator_type3 DRAW_COLOR_LINE
#property indicator_label3 "Bands middle; ZZLDown; ZZLUp"
#property indicator_color3 clrBlue, clrRed, clrLimeGreen
#property indicator_width3 2

#property indicator_type4 DRAW_LINE
#property indicator_label4 "Bands upper"
#property indicator_color4 clrBlue

#property indicator_type5 DRAW_LINE
#property indicator_label5 "Bands lower"
#property indicator_color5 clrBlue

//--- plot MA High lines
#property indicator_label6 "MAHigh5"
#property indicator_type6 DRAW_LINE
#property indicator_color6 clrDarkSlateGray
#property indicator_style6 STYLE_SOLID
#property indicator_width6 1

//--- plot MA High lines
#property indicator_label7 "MAHigh10"
#property indicator_type7 DRAW_LINE
#property indicator_color7 clrDarkSlateGray
#property indicator_style7 STYLE_SOLID
#property indicator_width7 1

//--- plot MA Low lines
#property indicator_label8 "MALow5"
#property indicator_type8 DRAW_LINE
#property indicator_color8 clrDarkSlateGray
#property indicator_style8 STYLE_SOLID
#property indicator_width8 1

//--- plot MA Low lines
#property indicator_label9 "MALow10"
#property indicator_type9 DRAW_LINE
#property indicator_color9 clrDarkSlateGray
#property indicator_style9 STYLE_SOLID
#property indicator_width9 1

//--- plot EMA50 (ganz vorne)
#property indicator_label10 "EMA50"
#property indicator_type10 DRAW_COLOR_LINE
#property indicator_color10 clrDarkTurquoise, clrYellow
#property indicator_style10 STYLE_SOLID
#property indicator_width10 3

//--- CSAK signals
#property indicator_label11 "CSAK Sell"
#property indicator_type11 DRAW_ARROW
#property indicator_color11 clrWhite
#property indicator_style11 STYLE_SOLID
#property indicator_width11 2

//--- CSAK signals
#property indicator_label12 "CSAK Buy"
#property indicator_type12 DRAW_ARROW
#property indicator_color12 clrYellow
#property indicator_style12 STYLE_SOLID
#property indicator_width12 2

//--- Extreme signals
#property indicator_label13 "Extreme Sell"
#property indicator_type13 DRAW_ARROW
#property indicator_color13 clrYellow
#property indicator_style13 STYLE_SOLID
#property indicator_width13 1

//--- Extreme signals
#property indicator_label14 "Extreme Buy"
#property indicator_type14 DRAW_ARROW
#property indicator_color14 clrYellow
#property indicator_style14 STYLE_SOLID
#property indicator_width14 1

//--- Momentum signals
#property indicator_label15 "CS Momentum Sell"
#property indicator_type15 DRAW_ARROW
#property indicator_color15 clrRed
#property indicator_style15 STYLE_SOLID
#property indicator_width15 1

//--- Momentum signals
#property indicator_label16 "CS Momentum Buy"
#property indicator_type16 DRAW_ARROW
#property indicator_color16 clrDodgerBlue
#property indicator_style16 STYLE_SOLID
#property indicator_width16 1

//--- Reentry signals
#property indicator_label17 "Reentry Sell"
#property indicator_type17 DRAW_ARROW
#property indicator_color17 clrWhite
#property indicator_style17 STYLE_SOLID
#property indicator_width17 1

//--- Reentry signals
#property indicator_label18 "Reentry Buy"
#property indicator_type18 DRAW_ARROW
#property indicator_color18 clrYellow
#property indicator_style18 STYLE_SOLID
#property indicator_width18 1

//--- ZoneZeroLoss plot
#property indicator_label19 "ZoneZeroLoss"
#property indicator_type19 DRAW_NONE

//--- TPW signals
#property indicator_label20 "TPW sell"
#property indicator_type20 DRAW_ARROW
#property indicator_color20 clrRed
#property indicator_style20 STYLE_SOLID
#property indicator_width20 1

//--- TPW signals
#property indicator_label21 "TPW buy"
#property indicator_type21 DRAW_ARROW
#property indicator_color21 clrGreen
#property indicator_style21 STYLE_SOLID
#property indicator_width21 1

//--- Rejection signals
#property indicator_label22 "Rejection EMA50 Sell"
#property indicator_type22 DRAW_ARROW
#property indicator_color22 clrRed
#property indicator_style22 STYLE_SOLID
#property indicator_width22 1

//--- Rejection signals
#property indicator_label23 "Rejection EMA50 Buy"
#property indicator_type23 DRAW_ARROW
#property indicator_color23 clrLimeGreen
#property indicator_style23 STYLE_SOLID
#property indicator_width23 1

//--- GAP signals
#property indicator_label24 "GAP Rejection Sell"
#property indicator_type24 DRAW_ARROW
#property indicator_color24 clrPink
#property indicator_style24 STYLE_SOLID
#property indicator_width24 1

//--- GAPsignals
#property indicator_label25 "GAP Rejection Buy"
#property indicator_type25 DRAW_ARROW
#property indicator_color25 clrPink
#property indicator_style25 STYLE_SOLID
#property indicator_width25 1

//--- Csak2 signals
#property indicator_label26 "CSAK2 Sell"
#property indicator_type26 DRAW_ARROW
#property indicator_color26 clrMagenta
#property indicator_style26 STYLE_SOLID
#property indicator_width26 1

//--- Csak2 signals
#property indicator_label27 "CSAK2 Buy"
#property indicator_type27 DRAW_ARROW
#property indicator_color27 clrYellow
#property indicator_style27 STYLE_SOLID
#property indicator_width27 1

//--- Cross signals
#property indicator_label28 "CrossEMA50mBB Sell"
#property indicator_type28 DRAW_ARROW
#property indicator_color28 clrIndianRed
#property indicator_style28 STYLE_SOLID
#property indicator_width28 1

//--- Cross signals
#property indicator_label29 "CrossEMA50mBB Buy"
#property indicator_type29 DRAW_ARROW
#property indicator_color29 clrGreen
#property indicator_style29 STYLE_SOLID
#property indicator_width29 1

//--- MHV signals
#property indicator_label30 "MHV Sell"
#property indicator_type30 DRAW_ARROW
#property indicator_color30 clrOrange
#property indicator_style30 STYLE_SOLID
#property indicator_width30 1

//--- MHV signals
#property indicator_label31 "MHV Buy"
#property indicator_type31 DRAW_ARROW
#property indicator_color31 clrOrange
#property indicator_style31 STYLE_SOLID
#property indicator_width31 1

//--- Reject plots
#property indicator_label32 "Wick touch Upper BB"
#property indicator_type32 DRAW_ARROW
#property indicator_color32 clrIndianRed
#property indicator_style32 STYLE_SOLID
#property indicator_width32 1

//--- Reject plots
#property indicator_label33 "Wick touch Lower BB"
#property indicator_type33 DRAW_ARROW
#property indicator_color33 clrGreen
#property indicator_style33 STYLE_SOLID
#property indicator_width33 1

//--- CSAA-Sell plots
#property indicator_label34 "CSAA Sell"
#property indicator_type34 DRAW_ARROW
#property indicator_color34 clrIndianRed
#property indicator_style34 STYLE_SOLID
#property indicator_width34 1

//--- CSAA-Buy plots
#property indicator_label35 "CSAA Buy"
#property indicator_type35 DRAW_ARROW
#property indicator_color35 clrGreen
#property indicator_style35 STYLE_SOLID
#property indicator_width35 1

//--- EMA50-Outside-BB
#property indicator_label36 "EMA50 Outside BB"
#property indicator_type36 DRAW_NONE

//--- modules
#include "Include/Inputs.mqh"
#include "Include/Globals.mqh"
#include "Include/Helpers.mqh"
#include "Include/Fractals.mqh"
#include "Include/Init.mqh"
#include "Include/Signals.mqh"
#include "Include/Telegram.mqh"

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   
   //--- indicator name
   IndicatorSetString(INDICATOR_SHORTNAME, "Bollinger Bands");
   //--- indexes draw begin settings

   //--- number of digits of indicator value
   IndicatorSetInteger(INDICATOR_DIGITS, Digits());

   SetupPlots();

   if (!CreateHandles())
   {
      return (INIT_FAILED);
   }

   BindBuffers();

   fr = InpFractalBarsLeft + InpFractalBarsRight + 1;

   //--- normale Initialisierung des Indikators
   return (INIT_SUCCEEDED);
}
//+------------------------------------------------------------------+
//| Bollinger Bands                                                  |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])

{

   if (rates_total < min_bars_needed)
      return (0);

   if (BarsCalculated(handleBands) != rates_total)
      return (prev_calculated);

   //--- we can copy not all data
   int to_copy;
   if (prev_calculated > rates_total || prev_calculated <= 0)
      to_copy = rates_total;
   else
   {
      to_copy = rates_total - prev_calculated;
      //--- last value is always copied
      to_copy++;
   }

   if (!CopyIndicatorBuffers(to_copy))
      return (0);

   // SIGNAL Cycle Start here
   int start;

   //--- clean up arrays
   if (prev_calculated < min_bars_needed)
   {
      start = min_bars_needed; // Wir starten erst ab Kerze 50

      ResetSignalBuffers();
   }
   else
      start = rates_total - fr;

   //--- main cycle of calculations
   for (int i = start; i < rates_total && !IsStopped(); i++)
   {
      CalculateSignals(i, open, high, low, close);
   }

   //--- den Wert prev_calculated für den nächsten Anruf zurückgeben
   return (rates_total);
}

//+------------------------------------------------------------------+
//| Indicator deinitialization function                              |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ReleaseHandles();
}


//+------------------------------------------------------------------+
//| Inputs.mqh - Indicator settings                                  |
//+------------------------------------------------------------------+
//--- input parameters 
int InpBandsPeriod = 20;         // Period
int InpBandsShift = 0;           // Shift
double InpBandsDeviations = 2.0; // Deviation

int InpEMA50Period = 50; // Period
int InpEMA90Period = 90; // Period

int InpMahi5Period = 5;   // Period
int InpMahi10Period = 10; // Period
int InpMalo5Period = 5;   // Period
int InpMalo10Period = 10; // Period

//--- NEU: Fractal Settings
int InpFractalBarsLeft = 1;  // Fractal Bars Left
int InpFractalBarsRight = 1; // Fractal Bars Right

//--- Signal visibility (nur Anzeige, Berechnung bleibt unverändert)
input group "Show / Hide Signals"
input bool InpShowCSAK = true;          // Show CSAK
input bool InpShowCSAK2 = true;         // Show CSAK2
input bool InpShowCSAA = true;          // Show CSAA
input bool InpShowExtreme = true;       // Show Extreme
input bool InpShowMomentum = true;      // Show CS Momentum
input bool InpShowReentry = true;       // Show Reentry
input bool InpShowTPW = true;           // Show TPW
input bool InpShowMHV = true;           // Show MHV
input bool InpShowRejectionEMA50 = true; // Show Rejection EMA50
input bool InpShowGAPRejection = true;  // Show GAP Rejection
input bool InpShowCrossEMA50mBB = true; // Show CrossEMA50mBB
input bool InpShowWickTouchBB = true;   // Show Wick touch BB


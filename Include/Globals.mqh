//+------------------------------------------------------------------+
//| Globals.mqh - Buffers, handles and state                         |
//+------------------------------------------------------------------+
//--- die Anzahl der Werte im Indikator Bollinger Bands gespeichert wird
int bars_calculated = 0;
int fr;

//--- indicator buffer
int lastFracUpBar = -1, lastFracDownBar = -1;

double FractalUpBuffer[];
double FractalDownBuffer[];

double MiddleBuffer[];
double MiddleBufferColors[];
double UpperBand[];
double LowerBand[];

double EMA50[];
double EMA50Colors[];
double ZeroLoss[];

double mahi5[];
double mahi10[];
double malo5[];
double malo10[];

// double prices[];

double csak_sell[];
double csak_buy[];
double csak2_sell[];
double csak2_buy[];

double ext_sell[];
double ext_buy[];

double mmt_sell[];
double mmt_buy[];

double ret_sell[];
double ret_buy[];

double tpw_sell[];
double tpw_buy[];

double rejectedEMA50_sell[];
double rejectedEMA50_buy[];

double MHV_sell[];
double MHV_buy[];

double GAPBBtoEMA50_sell[];
double GAPBBtoEMA50_buy[];

double CrossEMA50mBB_sell[];
double CrossEMA50mBB_buy[];

double ext_RejectBBUP[];
double ext_RejectBBDOWN[];

double maHighFill1[];
double maHighFill2[];

double maLowFill1[];
double maLowFill2[];

double csaa_sell[];
double csaa_buy[];

double EMA50outsideBB[];

//--- Arrays for calculations
double atrBuffer[];

int handleBands, handleEMA50, handleMAhi5, handleMAhi10, handleMAlo5, handleMAlo10,
    handleMAhi5H4, handleMAhi10H4, handleMAlo5H4, handleMAlo10H4, atrHandle;

int tpwsell = 0;
int tpwbuy = 0;

// NEU: Wir definieren einen Start-Offset.
// Da wir EMA50 und ATR14 nutzen, sollten wir mindestens 50 Kerzen warten,
// damit alle Buffer gültige Werte haben.
int min_bars_needed = 50;


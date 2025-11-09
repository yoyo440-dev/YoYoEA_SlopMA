//+------------------------------------------------------------------+
//|                                                YoYoSlopMA Basic |
//|                                     Minimal slope-based EA demo |
//+------------------------------------------------------------------+
#property strict
#property description "Simple slope-based entry/exit template"

//--- externals
input double  InpLots             = 0.10;
input int     InpSlippage         = 3;
input int     InpStopLossPips     = 50;
input int     InpTakeProfitPips   = 80;
input int     InpSlopeMAPeriod    = 50;
input ENUM_MA_METHOD InpMaMethod  = MODE_EMA;
input ENUM_APPLIED_PRICE InpPrice = PRICE_CLOSE;
input double  InpSlopeThreshold   = 0.15;     // slope in ATR units
input int     InpAtrPeriod        = 14;
input bool    InpUseNewBarFilter  = true;

//--- internal state
int      g_magic      = 54040123;
double   g_pip        = 0.0;
int      g_slippage   = 3;
datetime g_lastBarTime = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   g_pip      = PipPoint(Symbol());
   g_slippage = NormalizeInt(GetSlippage(Symbol(), InpSlippage));
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnTick()
  {
   if(!IsTradeAllowed())
      return;

   if(InpUseNewBarFilter)
     {
      datetime currentBar = iTime(Symbol(), PERIOD_CURRENT, 0);
      if(currentBar == g_lastBarTime)
         return;
      g_lastBarTime = currentBar;
     }

   double slope = ComputeSlope();
   double atr   = iATR(Symbol(), PERIOD_CURRENT, InpAtrPeriod, 0);
   if(atr <= 0.0)
      return;
   double normalizedSlope = slope / atr;

   ManageOpenPositions(normalizedSlope);
   TryOpenPositions(normalizedSlope);
  }
//+------------------------------------------------------------------+
void ManageOpenPositions(const double normalizedSlope)
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol() || OrderMagicNumber() != g_magic)
         continue;

      bool isBuy  = (OrderType() == OP_BUY);
      bool isSell = (OrderType() == OP_SELL);

      if(isBuy && normalizedSlope < 0.0)
         ClosePosition(OrderTicket());
      if(isSell && normalizedSlope > 0.0)
         ClosePosition(OrderTicket());
     }
  }
//+------------------------------------------------------------------+
void TryOpenPositions(const double normalizedSlope)
  {
   int buys  = CountPositions(OP_BUY);
   int sells = CountPositions(OP_SELL);

   if(normalizedSlope > InpSlopeThreshold && buys == 0)
      OpenPosition(OP_BUY);
   else if(normalizedSlope < -InpSlopeThreshold && sells == 0)
      OpenPosition(OP_SELL);
  }
//+------------------------------------------------------------------+
bool OpenPosition(const int cmd)
  {
   RefreshRates();
   double price  = (cmd == OP_BUY ? Ask : Bid);
   double target = (cmd == OP_BUY ? price + InpTakeProfitPips * g_pip
                                  : price - InpTakeProfitPips * g_pip);
   double stop   = (cmd == OP_BUY ? price - InpStopLossPips * g_pip
                                  : price + InpStopLossPips * g_pip);

   int ticket = OrderSend(Symbol(),
                          cmd,
                          InpLots,
                          price,
                          g_slippage,
                          stop,
                          target,
                          "SlopeEntry",
                          g_magic,
                          0,
                          clrDodgerBlue);
   return(ticket > 0);
  }
//+------------------------------------------------------------------+
void ClosePosition(const int ticket)
  {
   if(!OrderSelect(ticket, SELECT_BY_TICKET))
      return;

   double price = (OrderType() == OP_BUY ? Bid : Ask);
   OrderClose(ticket, OrderLots(), price, g_slippage, clrTomato);
  }
//+------------------------------------------------------------------+
int CountPositions(const int type)
  {
   int total = 0;
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
         continue;
      if(OrderSymbol() != Symbol() || OrderMagicNumber() != g_magic)
         continue;
      if(OrderType() == type)
         total++;
     }
   return(total);
  }
//+------------------------------------------------------------------+
double ComputeSlope()
  {
   double maNow   = iMA(Symbol(), PERIOD_CURRENT, InpSlopeMAPeriod, 0, InpMaMethod, InpPrice, 0);
   double maPrev  = iMA(Symbol(), PERIOD_CURRENT, InpSlopeMAPeriod, 0, InpMaMethod, InpPrice, 1);
   return(maNow - maPrev);
  }
//+------------------------------------------------------------------+

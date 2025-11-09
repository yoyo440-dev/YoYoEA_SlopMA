//+------------------------------------------------------------------+
//|                                              YoYoSlop&MAEA.mq4 |
//|                                                   Yoshio Yoshida |
//|                                                                  |
//+------------------------------------------------------------------+
#property copyright "Yoshio Yoshida"
#property link      ""
#property version   "1.00"
#property strict

#include <stdlib.mqh>
#include <YoYoInclude2.mqh>

#define MAGIC 54040100
#define COMMENT "YoYoSlop&MAEA"

//parameter
extern double Lots = 0.01;
extern int Slippage = 3;
extern string Comments = COMMENT;
extern double BandsLimitPoint = 5;
extern int BandsLimitDev = 2.0;
extern int LC = 50;
extern int TP = 50;
extern bool Mail = false;

//indicator パラメーター
extern int SlopePeriod=10;
extern ENUM_APPLIED_PRICE PriceMODE = PRICE_CLOSE;
extern double SlopeTrigar = 0.05;
extern int MA_SS_Period=9;
extern int MA_S_Period=13;
extern int MA_M_Period=25;
extern int MA_L_Period=75;
extern int MA_LL_Period=200;
extern ENUM_MA_METHOD MA_Mode=MODE_SMA;


//parameters
double UsePoint = Point;
int UseSlippage = Slippage;
double CalcPoint;
int CalcSlippage;
int Ticket_L = 0;
int Ticket_S = 0;
int Exit_L = 0;
int Exit_S = 0;

//////////////////////////////////////////////////////////////
datetime opentime=0;
int CurrentBar = 0;
int tradedBarC = 0;
int tradedBarO = 0;
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int init()
   {
      UsePoint = PipPoint(Symbol());
      UseSlippage = GetSlippage(Symbol(),Slippage);
      return(0);
   }  
////////////////////////////////////////////////////////////////////

//Start
int start()
{
   double Slope1 = iCustom(NULL,0,"slope",SlopePeriod,PriceMODE,0,1);
   double Slope2 = iCustom(NULL,0,"slope",SlopePeriod,PriceMODE,0,2);
   double DifMASL = iCustom(NULL,0,"MA_Dif",MA_SS_Period,MA_S_Period,MA_M_Period,MA_L_Period,MA_LL_Period,MA_Mode,0,1);
   double DifMASSM = iCustom(NULL,0,"MA_Dif",MA_SS_Period,MA_S_Period,MA_M_Period,MA_L_Period,MA_LL_Period,MA_Mode,1,1);
   double MA_SS1 = iMA(NULL,0,MA_SS_Period,0,MA_Mode,PRICE_CLOSE,1);
   double MA_SS2 = iMA(NULL,0,MA_SS_Period,0,MA_Mode,PRICE_CLOSE,2);
   double MA_S1 = iMA(NULL,0,MA_S_Period,0,MA_Mode,PRICE_CLOSE,1);
   double MA_S2 = iMA(NULL,0,MA_S_Period,0,MA_Mode,PRICE_CLOSE,2);
   double MA_M1 = iMA(NULL,0,MA_M_Period,0,MA_Mode,PRICE_CLOSE,1);
   double MA_M2 = iMA(NULL,0,MA_M_Period,0,MA_Mode,PRICE_CLOSE,2);
   double MA_L1 = iMA(NULL,0,MA_L_Period,0,MA_Mode,PRICE_CLOSE,1);
   double MA_L2 = iMA(NULL,0,MA_L_Period,0,MA_Mode,PRICE_CLOSE,2);
   double MA_LL1 = iMA(NULL,0,MA_LL_Period,0,MA_Mode,PRICE_CLOSE,1);
   double MA_LL2 = iMA(NULL,0,MA_LL_Period,0,MA_Mode,PRICE_CLOSE,2);
   
//LongPotion Close

OrderSelect(Ticket_L,SELECT_BY_TICKET);
double L_OpenPricce = OrderOpenPrice();

//TP
if((L_OpenPricce + TP*UsePoint <= Bid)
   && (Ticket_L != 0 && Ticket_L != -1))
   {
   
   Exit_L = CloseBuyOrder(Symbol(),Ticket_L,UseSlippage,Mail);
   if(Exit_L ==1)
      {
      Ticket_L=0;
      }
   }
   
//LC
if((L_OpenPricce - LC*UsePoint >= Bid)
   && (Ticket_L != 0 && Ticket_L != -1))
   {
   
   Exit_L = CloseBuyOrder(Symbol(),Ticket_L,UseSlippage,Mail);
   if(Exit_L ==1)
      {
      Ticket_L=0;
      } 
   }


///////////////////////////////////////////////////////////   
//Short Position Close

OrderSelect(Ticket_S,SELECT_BY_TICKET);
double S_OpenPrice = OrderOpenPrice();

//TP
if((S_OpenPrice - TP*UsePoint >= Ask)
   && (Ticket_S != 0 && Ticket_S != -1))
   {
   Exit_S = CloseSellOrder(Symbol(),Ticket_S,UseSlippage,Mail);
   if(Exit_S ==1)
      {
      Ticket_S=0;
      }
   }
   
//LC
if((S_OpenPrice + LC*UsePoint <= Ask)
   && (Ticket_S != 0 && Ticket_S != -1))
   {
   Exit_S = CloseSellOrder(Symbol(),Ticket_S,UseSlippage,Mail);
   if(Exit_S ==1)
      {
      Ticket_S=0;
      }
   }
   
   
 //LongExit
if(
///////////////////////////////////////////////////////////////////////////////////////////////////

(Close[1] < MA_SS1)
///////////////////////////////////////////////////////////////////////////////////////////////////
 &&(Ticket_L != 0 && Ticket_L !=-1))
       
//////////////////////////////////////////////////////////   
   {
   
   Exit_L = CloseBuyOrder(Symbol(),Ticket_L,UseSlippage,Mail);
   if(Exit_L == 1)
      {
      Ticket_L = 0;
      }
}  
//ShortExit

//////////////////////////////////////////////////////////////////////////////

if(
/////////////////////////////////////////////////////////////////////////////
(Close[1] > MA_SS1)

////////////////////////////////////////////////////////////////////////////

  && (Ticket_S != 0 && Ticket_S != -1))
   
//////////////////////////////////////////////////////////////////////////////
   {
   Exit_S = CloseSellOrder(Symbol(),Ticket_S,UseSlippage,Mail);
   
   if(Exit_S == 1)
   {
      Ticket_S = 0;
   }
}

//Signal
///////////////////////////////////////////////////////////////////////////////
//Long Sygnal
      CurrentBar = iBarShift(NULL,0,TimeCurrent(),false);
      tradedBarO = iBarShift(NULL,0,opentime,false);
/////////////////////////////////////////////////////////////////////////////////////////

if(

(CurrentBar != tradedBarO)&&

/////////////////////////////////////////////////////////////////////////////////////////
  (Slope2 < 0 && Slope1>0)
//////////////////////////////////////////////////////////////////////////////////////////
   && (Ticket_L == 0 || Ticket_L == -1)
   && (Ticket_S == 0 || Ticket_S == -1))
   
   {
         Ticket_L = OpenBuyOrder(Symbol(),Lots,UseSlippage,MAGIC,Comments,Mail);
         if(Ticket_L != 0 || Ticket_L != -1)
         { 
            OrderSelect(Ticket_L,SELECT_BY_TICKET);
            opentime = OrderOpenTime();
         }
      }
//Short Sygnal

///////////////////////////////////////////////////////////////////////////////////////////////

if(

(CurrentBar != tradedBarO)
&&
///////////////////////////////////////////////////////////////////////////////////////////////
 (Slope2>0 && Slope1<0)
///////////////////////////////////////////////////////////////////////////////////////////////
   && (Ticket_S==0 || Ticket_S == -1)
   && (Ticket_L==0 || Ticket_L == -1)) 
   
   {
         Ticket_S = OpenSellOrder(Symbol(),Lots,UseSlippage,MAGIC,Comments,Mail);
         if(Ticket_S != 0 || Ticket_S != -1)
         { 
            OrderSelect(Ticket_S,SELECT_BY_TICKET);
            opentime = OrderOpenTime(); 
         }
      }   
   return(0);
}

      
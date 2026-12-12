// Windowed Windows builds only. Keep the system's client rectangle and
// sizing loop. Nothing is drawn into Godot's viewport or its input space.
#include "window_cut.h"
#include <godot_cpp/core/class_db.hpp>
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <algorithm>
#include <initializer_list>
#include <windows.h>
#include <windowsx.h>
#include <commctrl.h>
#include <dwmapi.h>
#pragma comment(lib, "comctl32.lib")
#pragma comment(lib, "dwmapi.lib")
#pragma comment(lib, "gdi32.lib")
#pragma comment(lib, "user32.lib")

namespace {
HWND owner = nullptr;
int hot = -1, held = -1;
DWMNCRENDERINGPOLICY previous = DWMNCRP_USEWINDOWSTYLE;
constexpr COLORREF ink = RGB(12,15,19), bone = RGB(227,232,237), red = RGB(159,29,51);
struct Frame {
	RECT rect{}, client{};
	int w, h, top, unit, button;
	Frame(HWND win) {
		GetWindowRect(win, &rect);
		GetClientRect(win, &client);
		MapWindowPoints(win, nullptr, reinterpret_cast<POINT *>(&client), 2);
		OffsetRect(&client, -rect.left, -rect.top);
		w = rect.right - rect.left;
		h = rect.bottom - rect.top;
		top = IsZoomed(win) ? client.left : std::max(2L, client.left / 2);
		unit = client.top - top;
		button = unit * 3 / 2;
	}
	int hit(int x, int y) const {
		x -= rect.left; y -= rect.top;
		if (unit < 10 || y < top || y >= client.top || x < client.right - button*3 || x >= client.right) return -1;
		return (client.right - x - 1) / button;
	}
};

// Supersample only the black margins. The game owns every client pixel.
constexpr int ss = 3;
constexpr COLORREF ash = RGB(82,84,86), grey = RGB(154,158,161);

template<typename Draw>
void strip(HDC target,int x,int y,int width,int height,Draw draw) {
	if (width < 1 || height < 1) return;
	HDC dc = CreateCompatibleDC(target);
	if (!dc) return;
	HBITMAP plate = CreateCompatibleBitmap(target,ss*width,ss*height);
	if (plate) {
		auto old = SelectObject(dc,plate);
		SelectObject(dc,GetStockObject(NULL_PEN));
		SelectObject(dc,GetStockObject(DC_BRUSH));
		SetDCBrushColor(dc,ink);
		RECT edge{0,0,width*ss,height*ss};
		FillRect(dc,&edge,(HBRUSH)GetStockObject(DC_BRUSH));
		draw(dc);
		int saved = SaveDC(target);
		SetStretchBltMode(target,HALFTONE);
		SetBrushOrgEx(target,0,0,nullptr);
		StretchBlt(target,x,y,width,height,dc,0,0,width*ss,height*ss,SRCCOPY);
		RestoreDC(target,saved);
		SelectObject(dc,old);
		DeleteObject(plate);
	}
	DeleteDC(dc);
}

struct Carving {
	HDC dc;
	int x,y,unit,mirror=1;
	bool upright=false;
	// Coordinates in 32nds of the local drawing, mirrored before the turn.
	void operator()(COLORREF colour,std::initializer_list<POINT> path) const {
		POINT pts[40]; int n=0;
		if (path.size()>40) return;
		for (auto p : path) {
			int u=MulDiv(p.x,unit,32), v=MulDiv(p.y,unit,32);
			pts[n++] = upright ? POINT{x+mirror*v,y+u} : POINT{x+mirror*u,y+v};
		}
		SetDCBrushColor(dc,colour);
		Polygon(dc,pts,n);
	}
};

// A broken dry edge on the outside of a solid black margin. Leave the
// inner edge quiet so it never competes with enemy telegraphs or the HUD.
void rail(HDC screen,int x,int y,int length,int width,bool upright,int side) {
	strip(screen,x,y,upright ? width : length,upright ? length : width,[&](HDC dc) {
		const int d=width*ss, l=length*ss;
		const int rim=side>0 ? 0 : d;
		Carving cut{dc,upright ? rim : 0,upright ? 0 : rim,32,side,upright};
		cut(ash,{{0,0},{l,0},{l,3},{l*3/4,2},{l/2,4},{l/3,2},{0,3}});
		if (width<4) return;
		for (int i=0;i<3;i++) {
			int a=i==0 ? 0 : i==1 ? l*5/9 : l-d*9;
			int b=i==1 ? d*5 : d*9;
			cut(grey,{{a,2},{a+b/4,6},{a+b/3,4},{a+b,3},{a+b/4,3}});
			cut(ash,{{a,9},{a+b/5,7},{a+b/2,9},{a+b/6,10}});
		}
	});
}

// The Lead Rat's three-point crown, with the same curved cut along its band.
void crown(Carving c,COLORREF ivory) {
	c(ivory,{{-15,-7},{-7,0},{0,-12},{7,-1},{15,-8},{12,8},{4,10},{-5,10},{-13,8}});
	c(ink,{{-12,3},{-4,5},{8,4},{12,2},{9,6},{-4,7}});
	c(ink,{{-2,-2},{0,-7},{2,-2},{0,2}});
	c(ink,{{-10,0},{-6,2},{-8,3}});
	c(red,{{-3,8},{0,6},{3,8},{0,11}});
}

void paint(HWND win) {
	if (IsIconic(win) || !(GetWindowLongPtr(win,GWL_STYLE) & WS_CAPTION)) return;
	Frame f(win);
	if (f.unit < 10 || f.w < 1) return;
	HDC screen=GetWindowDC(win);
	if (!screen) return;
	rail(screen,0,f.client.top,f.client.bottom-f.client.top,f.client.left,true,1);
	rail(screen,f.client.right,f.client.top,f.client.bottom-f.client.top,f.w-f.client.right,true,-1);
	rail(screen,0,f.client.bottom,f.w,f.h-f.client.bottom,false,-1);
	strip(screen,0,0,f.w,f.client.top,[&](HDC dc) {
		const int w=f.w*ss,h=f.client.top*ss,u=f.unit*ss,cy=h-u/2-ss;
		const COLORREF ivory=GetActiveWindow()==win ? bone : grey;
		Carving edge{dc,0,0,32};
		edge(ash,{{0,0},{w,0},{w,ss},{w/3,ss-1},{0,ss}});
		edge(ash,{{0,h-2},{w/3,h-3},{w,h-1},{w,h},{0,h}});
		int end=(f.client.right-3*f.button)*ss;
		if (end>3*u) {
			int cx=f.client.left*ss+u/2;
			crown({dc,cx,cy,u*4/5},ivory);
			SetBkMode(dc,TRANSPARENT);
			SetTextColor(dc,ivory);
			HFONT font=CreateFontW(-u*54/100,0,0,0,FW_NORMAL,FALSE,FALSE,FALSE,DEFAULT_CHARSET,0,0,ANTIALIASED_QUALITY,0,L"Georgia");
			if (font) {
				auto prev=SelectObject(dc,font);
				RECT title{cx+u*3/4,cy-u/2,end-u/3,cy+u/2};
				DrawTextW(dc,L"Black Death: Rise of the Rat King",-1,&title,DT_LEFT|DT_VCENTER|DT_SINGLELINE|DT_END_ELLIPSIS|DT_NOPREFIX);
				SelectObject(dc,prev);
				DeleteObject(font);
			}
		}
		for (int i=0;i<3;++i) {
			int cx=(f.client.right-i*f.button-f.button/2)*ss;
			bool over=hot==i;
			Carving cut{dc,cx,cy,u};
			if (over) {
				cut(i==0 ? red : bone,{{-20,-11},{-9,-14},{-12,-12},{19,-13},{16,-10},{21,-10},{18,10},{7,12},{10,10},{-19,13},{-16,10},{-20,9}});
				if (held==i) cut.y+=ss;
			}
			COLORREF mark=over ? (i==0 ? bone : ink) : ivory;
			if (i==0) {
				cut(mark,{{-10,-9},{-5,-8},{2,-1},{10,10},{5,8},{-4,-1}});
				cut(mark,{{-10,10},{-6,3},{8,-10},{9,-6},{1,2}});
			} else if (i==1) {
				if (IsZoomed(win)) {
					cut(mark,{{-5,-9},{10,-10},{9,5},{6,5},{7,-7},{-5,-6}});
					cut.x-=u/16; cut.y+=u/16; cut.unit=u*4/5;
				}
				cut(mark,{{-9,-8},{9,-9},{8,8},{-8,9}});
				cut(over ? bone : ink,{{-6,-5},{6,-6},{5,6},{-6,5}});
			} else {
				cut(mark,{{-10,6},{-7,4},{11,4},{7,7},{-9,8}});
			}
		}
	});
	ReleaseDC(win,screen);
}

LRESULT CALLBACK frame_proc(HWND win, UINT msg, WPARAM wp, LPARAM lp, UINT_PTR id, DWORD_PTR) {
	switch (msg) {
	case WM_NCHITTEST: {
		LRESULT result = DefSubclassProc(win,msg,wp,lp);
		int i = Frame(win).hit(GET_X_LPARAM(lp),GET_Y_LPARAM(lp));
		if (i >= 0) return i==0 ? HTCLOSE : i==1 ? HTMAXBUTTON : HTMINBUTTON;
		if (result==HTCLOSE || result==HTMAXBUTTON || result==HTMINBUTTON) return HTCAPTION;
		return result;
	}
	case WM_NCMOUSEMOVE:
	case WM_NCLBUTTONDOWN:
	case WM_NCLBUTTONDBLCLK: {
		int i = Frame(win).hit(GET_X_LPARAM(lp),GET_Y_LPARAM(lp));
		if (msg!=WM_NCMOUSEMOVE && i>=0) {
			held = hot = i;
			SetCapture(win); paint(win);
			return 0;
		}
		if (i!=hot) {
			hot=i;
			TRACKMOUSEEVENT t{sizeof(t),TME_LEAVE|TME_NONCLIENT,win,0};
			TrackMouseEvent(&t);
			paint(win);
		}
		if (i>=0) return 0;
		break;
	}
	case WM_MOUSEMOVE:
	case WM_LBUTTONUP:
		if (held>=0) {
			POINT p{GET_X_LPARAM(lp),GET_Y_LPARAM(lp)};
			ClientToScreen(win,&p);
			int i=Frame(win).hit(p.x,p.y);
			if (msg==WM_LBUTTONUP) {
				int clicked=held;
				held=hot=-1; ReleaseCapture(); paint(win);
				if (clicked==i) PostMessageW(win,WM_SYSCOMMAND,i==0 ? SC_CLOSE : i==2 ? SC_MINIMIZE : IsZoomed(win) ? SC_RESTORE : SC_MAXIMIZE,0);
			} else if (hot!=i) {hot=i; paint(win);}
			return 0;
		}
		break;
	case WM_CAPTURECHANGED:
		held=-1;
		[[fallthrough]];
	case WM_NCMOUSELEAVE:
		if (hot>=0) {hot=-1; paint(win);}
		break;
	case WM_NCPAINT:
	case WM_NCACTIVATE:
	case WM_SETTEXT:
	case WM_SIZE:
	case WM_SETICON: {
		auto result=DefSubclassProc(win,msg,wp,lp);
		paint(win);
		return result;
	}
	case WM_NCDESTROY:
		RemoveWindowSubclass(win,frame_proc,id);
		owner=nullptr;
		break;
	}
	return DefSubclassProc(win,msg,wp,lp);
}
}
#endif

void godot::WindowCut::apply(int64_t handle) {
#ifdef _WIN32
	auto win=reinterpret_cast<HWND>(handle);
	if (owner==win) return;
	if (owner) {
		RemoveWindowSubclass(owner,frame_proc,1);
		if (held>=0 && GetCapture()==owner) ReleaseCapture();
		held=hot=-1;
		DwmSetWindowAttribute(owner,DWMWA_NCRENDERING_POLICY,&previous,sizeof(previous));
		RedrawWindow(owner,nullptr,nullptr,RDW_FRAME|RDW_INVALIDATE);
		owner=nullptr;
	}
	if (!win || GetWindowThreadProcessId(win,nullptr)!=GetCurrentThreadId()) return;
	if (!SetWindowSubclass(win,frame_proc,1,0)) return;
	owner=win;
	DWMNCRENDERINGPOLICY policy=DWMNCRP_DISABLED;
	DwmSetWindowAttribute(win,DWMWA_NCRENDERING_POLICY,&policy,sizeof(policy));
	paint(win);
#endif
}

void godot::WindowCut::_bind_methods() {
	ClassDB::bind_static_method("WindowCut", D_METHOD("apply","handle"), &WindowCut::apply);
}

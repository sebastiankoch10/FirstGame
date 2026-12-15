// Offline conversion of illustrated atlases to the native K67 sprite format.
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Collections.Generic;
using System.Linq;

public static class PixelExport {
    static int Channel(double x) { return Math.Min(255, Math.Max(0, (int)Math.Round(x))); }
    static int Distance(Color a,Color b) {
        int r=a.R-b.R,g=a.G-b.G,bv=a.B-b.B;
        return 3*r*r+5*g*g+2*bv*bv;
    }
    static int Closest(Color c, Color[] palette) {
        int best=0,dist=int.MaxValue;
        for(int i=0;i<palette.Length;i++){
            int d=Distance(c,palette[i]);
            if(d<dist){best=i;dist=d;}
        }
        return best;
    }
    // Seed on the darkest swatch, then farthest point. Refine jointly over all poses without dithering.
    static Color[] Palette(List<Color> values,int limit) {
        Color[] pal=new Color[limit];
        int[] dist=Enumerable.Repeat(int.MaxValue,values.Count).ToArray();
        pal[0]=values.OrderBy(c=>c.R+2*c.G+c.B).First();
        for(int n=1;n<limit;n++){
            int k=0;
            for(int i=0;i<dist.Length;i++){
                dist[i]=Math.Min(dist[i],Distance(values[i],pal[n-1]));
                if(dist[i]>dist[k])k=i;
            }
            pal[n]=values[k];
        }
        for(int pass=0;pass<6;pass++){
            int[] r=new int[limit],g=new int[limit],b=new int[limit],count=new int[limit];
            foreach(Color c in values){
                int k=Closest(c,pal);r[k]+=c.R;g[k]+=c.G;b[k]+=c.B;count[k]++;
            }
            for(int k=0;k<limit;k++)if(count[k]>0)pal[k]=Color.FromArgb(r[k]/count[k],g[k]/count[k],b[k]/count[k]);
        }
        return pal;
    }
    public static Bitmap Cell(string path,int[] src,int[] dst,int[] size){
        var result=new Bitmap(size[0],size[1]);
        using(var atlas=new Bitmap(path))
        using(var stamp=new Bitmap(dst[2]+2,dst[3]+2)){
            using(var g=Graphics.FromImage(stamp)){
                g.InterpolationMode=InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode=PixelOffsetMode.Half;
                g.DrawImage(atlas,new Rectangle(1,1,dst[2],dst[3]),src[0],src[1],src[2],src[3],GraphicsUnit.Pixel);
            }
            for(int y=1;y<=dst[3];y++)for(int x=1;x<=dst[2];x++){
                var c=stamp.GetPixel(x,y);
                if(c.A<113)continue;
                int r=0,g=0,b=0,n=0;
                foreach(var pos in new[]{new Point(x-1,y),new Point(x+1,y),new Point(x,y-1),new Point(x,y+1)}){
                    var v=stamp.GetPixel(pos.X,pos.Y);
                    if(v.A>=113){r+=v.R;g+=v.G;b+=v.B;n++;}
                }
                if(n==0)continue;
                double amount=.36;
                double edge=n<4?.73:1;
                c=Color.FromArgb(Channel(edge*(c.R+amount*(c.R-r/n))),Channel(edge*(c.G+amount*(c.G-g/n))),Channel(edge*(c.B+amount*(c.B-b/n))));
                result.SetPixel(dst[0]+x-1,dst[1]+y-1,c);
            }
        }
        return result;
    }
    // Lift the blue-violet fur planes against slate without touching the green leaves, warm hands or contour.
    public static void Fur(Bitmap cell) {
        for(int y=0;y<cell.Height;y++)for(int x=0;x<cell.Width;x++){
            var c=cell.GetPixel(x,y);
            if(c.A==0 || c.B<c.R+5 || c.B<c.G+6)continue;
            double v=Math.Min(1,Math.Max(0,(c.B-36)/35.0));
            cell.SetPixel(x,y,Color.FromArgb(Channel(c.R+v*40),Channel(c.G+v*59),Channel(c.B+v*62)));
        }
    }
    // Cool the leg segments, reserving the brightest pearl lights for the face and drapery.
    public static void Chitin(Bitmap piece) {
        for(int y=0;y<piece.Height;y++)for(int x=0;x<piece.Width;x++){
            var c=piece.GetPixel(x,y);
            if(c.A==0)continue;
            double shine=Math.Max(0,(c.G-206)/49.0);
            piece.SetPixel(x,y,Color.FromArgb(Channel(c.R*.65+shine*41+5),
                Channel(c.G*.61+shine*37+3),Channel(c.B*.78+shine*19+15)));
        }
    }
    public static void Index(Bitmap[] frames,int limit){
        var all=new List<Color>();
        foreach(var frame in frames)for(int y=0;y<frame.Height;y++)for(int x=0;x<frame.Width;x++){
            var c=frame.GetPixel(x,y); if(c.A==255)all.Add(c);
        }
        var palette=Palette(all,limit);
        foreach(var frame in frames)for(int y=0;y<frame.Height;y++)for(int x=0;x<frame.Width;x++){
            var c=frame.GetPixel(x,y);
            if(c.A==255)frame.SetPixel(x,y,palette[Closest(c,palette)]);
        }
    }
    public static void Scale(Bitmap sheet,string path,int multiple) {
        using(var large=new Bitmap(sheet.Width*multiple,sheet.Height*multiple)){
            using(var g=Graphics.FromImage(large)){
                g.InterpolationMode=InterpolationMode.NearestNeighbor;
                g.PixelOffsetMode=PixelOffsetMode.Half;
                g.DrawImage(sheet,new Rectangle(0,0,large.Width,large.Height),0,0,sheet.Width,sheet.Height,GraphicsUnit.Pixel);
            }
            large.Save(path,ImageFormat.Png);
        }
    }
}

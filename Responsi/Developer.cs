using System;
using System.Collections.Generic;
using System.Text;

namespace Responsi
{
    public abstract class Developer
    {
        private string nama;
        private int fitur;
        private int bug;

        public string Nama { get { return nama; } set { nama = value; } }
        public int Fitur { get { return fitur; } set { fitur = value; } }
        public int Bug { get { return bug; } set { bug = value; } }

        public abstract int HitungSkor();
        public abstract decimal HitungGaji();

        public static Developer Buat(string status)
        {
            if (status == "full time")
                return new FullTimeDeveloper();
            else
                return new FreelanceDeveloper();
        }
    }

    public class FullTimeDeveloper : Developer
    {
        public override int HitungSkor()
        {
            return 10 * Fitur - 5 * Bug;
        }

        public override decimal HitungGaji()
        {
            return 5000000 + HitungSkor() * 20000;
        }
    }

    public class FreelanceDeveloper : Developer
    {
        public override int HitungSkor()
        {
            if (Fitur == 0) return 0;

            double skor = 100.0 * (1 - (2.0 * Bug) / (3.0 * Fitur));
            if (skor < 0) return 0;
            return (int)Math.Round(skor);
        }

        public override decimal HitungGaji()
        {
            int skor = HitungSkor();

            if (skor >= 80) return 500000 * Fitur;
            else if (skor >= 50) return 400000 * Fitur;
            else return 250000 * Fitur;
        }
    }
}
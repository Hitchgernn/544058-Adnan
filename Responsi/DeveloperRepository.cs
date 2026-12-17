using System;
using System.Collections.Generic;
using System.Text;
using System.Data;
using Npgsql;

namespace Responsi
{
    internal class DeveloperRepository
    {
        private const string conn = "Host=localhost;Port=5432;Username=postgres;Password=adnan;Database=latihan-2025";

        public DataTable LoadProyek()
        {
            using (NpgsqlConnection c = new NpgsqlConnection(conn))
            {
                c.Open();
                NpgsqlCommand cmd = new NpgsqlCommand("select * from proyek_select()", c);
                DataTable dt = new DataTable();
                dt.Load(cmd.ExecuteReader());
                return dt;
            }
        }

        public DataTable LoadDeveloper()
        {
            DataTable dt = new DataTable();
            using (NpgsqlConnection c = new NpgsqlConnection(conn))
            {
                c.Open();
                NpgsqlCommand cmd = new NpgsqlCommand("select * from dev_select()", c);
                dt.Load(cmd.ExecuteReader());
            }

            dt.Columns.Add("skor", typeof(int));
            dt.Columns.Add("gaji", typeof(decimal));

            foreach (DataRow row in dt.Rows)
            {
                // POLIMORFISME: rumus yang dipakai tergantung status
                Developer dev = Developer.Buat(row["_status_kontrak"].ToString());
                dev.Nama = row["_nama_dev"].ToString();
                dev.Fitur = Convert.ToInt32(row["_fitur_selesai"]);
                dev.Bug = Convert.ToInt32(row["_jumlah_bug"]);

                row["skor"] = dev.HitungSkor();
                row["gaji"] = dev.HitungGaji();
            }

            return dt;
        }

        public bool Insert(string nama, string idProyek, string status, int fitur, int bug)
        {
            using (NpgsqlConnection c = new NpgsqlConnection(conn))
            {
                c.Open();
                NpgsqlCommand cmd = new NpgsqlCommand(
                    "select dev_insert(:_nama, :_id_proyek, :_status, :_fitur, :_bug)", c);
                cmd.Parameters.AddWithValue("_nama", nama);
                cmd.Parameters.AddWithValue("_id_proyek", idProyek);
                cmd.Parameters.AddWithValue("_status", status);
                cmd.Parameters.AddWithValue("_fitur", fitur);
                cmd.Parameters.AddWithValue("_bug", bug);
                return (int)cmd.ExecuteScalar() == 1;
            }
        }

        public bool Update(string id, string nama, string idProyek, string status, int fitur, int bug)
        {
            using (NpgsqlConnection c = new NpgsqlConnection(conn))
            {
                c.Open();
                NpgsqlCommand cmd = new NpgsqlCommand(
                    "select dev_update(:_id, :_nama, :_id_proyek, :_status, :_fitur, :_bug)", c);
                cmd.Parameters.AddWithValue("_id", id);
                cmd.Parameters.AddWithValue("_nama", nama);
                cmd.Parameters.AddWithValue("_id_proyek", idProyek);
                cmd.Parameters.AddWithValue("_status", status);
                cmd.Parameters.AddWithValue("_fitur", fitur);
                cmd.Parameters.AddWithValue("_bug", bug);
                return (int)cmd.ExecuteScalar() == 1;
            }
        }

        public bool Delete(string id)
        {
            using (NpgsqlConnection c = new NpgsqlConnection(conn))
            {
                c.Open();
                NpgsqlCommand cmd = new NpgsqlCommand("select dev_delete(:_id)", c);
                cmd.Parameters.AddWithValue("_id", id);
                return (int)cmd.ExecuteScalar() == 1;
            }
        }
    }
}
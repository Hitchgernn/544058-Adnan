namespace Responsi
{
    public partial class Form1 : Form
    {
        private DeveloperRepository repo = new DeveloperRepository();
        private string idTerpilih = null;

        public Form1()
        {
            InitializeComponent();
            BuatTampilan();
        }

        private TextBox tbNama, tbFitur, tbBug;
        private ComboBox cbProyek, cbStatus;
        private Button btnInsert, btnUpdate, btnDelete;
        private DataGridView dgvData;

        private void BuatTampilan()
        {
            Text = "Developer Tracker";
            ClientSize = new Size(880, 575);
            StartPosition = FormStartPosition.CenterScreen;

            // Judul
            Controls.Add(new Label
            {
                Text = "Developer Team Performance Tracker",
                Font = new Font("Segoe UI", 14F, FontStyle.Bold),
                Location = new Point(20, 15),
                AutoSize = true
            });

            // Kolom kiri: data developer
            TambahLabel("Nama Developer", 20, 65);
            tbNama = new TextBox { Location = new Point(150, 62), Width = 220 };

            TambahLabel("Pilih Proyek", 20, 100);
            cbProyek = new ComboBox { Location = new Point(150, 97), Width = 220, DropDownStyle = ComboBoxStyle.DropDownList };

            TambahLabel("Status Kontrak", 20, 135);
            cbStatus = new ComboBox { Location = new Point(150, 132), Width = 220, DropDownStyle = ComboBoxStyle.DropDownList };

            // Kolom kanan: data kinerja
            TambahLabel("Fitur Selesai", 400, 65);
            tbFitur = new TextBox { Location = new Point(510, 62), Width = 100 };

            TambahLabel("Jumlah Bug", 400, 100);
            tbBug = new TextBox { Location = new Point(510, 97), Width = 100 };

            // Tombol
            btnInsert = new Button { Text = "INSERT", Location = new Point(20, 178), Size = new Size(100, 34) };
            btnUpdate = new Button { Text = "UPDATE", Location = new Point(130, 178), Size = new Size(100, 34) };
            btnDelete = new Button { Text = "DELETE", Location = new Point(240, 178), Size = new Size(100, 34) };

            // Grid
            dgvData = new DataGridView
            {
                Location = new Point(20, 225),
                Size = new Size(840, 330),
                Anchor = AnchorStyles.Top | AnchorStyles.Bottom | AnchorStyles.Left | AnchorStyles.Right,
                ReadOnly = true,
                AllowUserToAddRows = false,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                RowHeadersVisible = false,
                MultiSelect = false
            };

            // Sambungkan event (pengganti double-click di Designer)
            Load += Form1_Load;
            btnInsert.Click += btnInsert_Click;
            btnUpdate.Click += btnUpdate_Click;
            btnDelete.Click += btnDelete_Click;
            dgvData.CellClick += dgvData_CellClick;

            Controls.AddRange(new Control[] { tbNama, cbProyek, cbStatus, tbFitur, tbBug, btnInsert, btnUpdate, btnDelete, dgvData });
        }

        private void TambahLabel(string teks, int x, int y)
        {
            Controls.Add(new Label { Text = teks, Location = new Point(x, y), AutoSize = true });
        }

        private void Form1_Load(object sender, EventArgs e)
        {
            try
            {
                cbStatus.Items.Add("full time");
                cbStatus.Items.Add("freelance");

                cbProyek.DataSource = repo.LoadProyek();
                cbProyek.DisplayMember = "_nama_proyek";
                cbProyek.ValueMember = "_id_proyek";

                LoadData();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void LoadData()
        {
            dgvData.DataSource = repo.LoadDeveloper();
            dgvData.Columns["_id_proyek"].Visible = false;
            dgvData.Columns["_budget"].Visible = false;
            dgvData.Columns["gaji"].DefaultCellStyle.Format = "N0";
            Bersihkan();
        }

        private void dgvData_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex < 0) return;

            DataGridViewRow r = dgvData.Rows[e.RowIndex];
            idTerpilih = r.Cells["_id_dev"].Value.ToString();
            tbNama.Text = r.Cells["_nama_dev"].Value.ToString();
            cbProyek.SelectedValue = r.Cells["_id_proyek"].Value.ToString();
            cbStatus.Text = r.Cells["_status_kontrak"].Value.ToString();
            tbFitur.Text = r.Cells["_fitur_selesai"].Value.ToString();
            tbBug.Text = r.Cells["_jumlah_bug"].Value.ToString();
        }

        private void btnInsert_Click(object sender, EventArgs e)
        {
            int fitur, bug;
            if (!InputValid(out fitur, out bug)) return;

            try
            {
                if (repo.Insert(tbNama.Text, cbProyek.SelectedValue.ToString(), cbStatus.Text, fitur, bug))
                {
                    MessageBox.Show("Data berhasil ditambahkan");
                    LoadData();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void btnUpdate_Click(object sender, EventArgs e)
        {
            if (idTerpilih == null)
            {
                MessageBox.Show("Pilih baris data dulu");
                return;
            }

            int fitur, bug;
            if (!InputValid(out fitur, out bug)) return;

            try
            {
                if (repo.Update(idTerpilih, tbNama.Text, cbProyek.SelectedValue.ToString(), cbStatus.Text, fitur, bug))
                {
                    MessageBox.Show("Data berhasil diubah");
                    LoadData();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void btnDelete_Click(object sender, EventArgs e)
        {
            if (idTerpilih == null)
            {
                MessageBox.Show("Pilih baris data dulu");
                return;
            }

            if (MessageBox.Show("Yakin hapus data ini?", "Konfirmasi", MessageBoxButtons.YesNo) != DialogResult.Yes)
                return;

            try
            {
                if (repo.Delete(idTerpilih))
                {
                    MessageBox.Show("Data berhasil dihapus");
                    LoadData();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        // Error handling input
        private bool InputValid(out int fitur, out int bug)
        {
            fitur = 0;
            bug = 0;

            if (tbNama.Text == "" || cbProyek.SelectedIndex == -1 || cbStatus.SelectedIndex == -1)
            {
                MessageBox.Show("Nama, proyek, dan status wajib diisi");
                return false;
            }
            if (!int.TryParse(tbFitur.Text, out fitur) || !int.TryParse(tbBug.Text, out bug) || fitur < 0 || bug < 0)
            {
                MessageBox.Show("Fitur dan bug harus angka 0 atau lebih");
                return false;
            }
            return true;
        }

        private void Bersihkan()
        {
            idTerpilih = null;
            tbNama.Text = "";
            tbFitur.Text = "";
            tbBug.Text = "";
            cbStatus.SelectedIndex = -1;
            cbProyek.SelectedIndex = -1;
            cbProyek.SelectedIndex = -1;   // 2x: ComboBox ber-DataSource kadang belum kosong kalau sekali
        }
    }
}
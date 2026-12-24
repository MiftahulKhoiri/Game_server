"""Pembantu scripts/tld-offline-test.sh: mengubah dan memeriksa database server UJI sementara.

kaya <salinan.json>  : beri akun "Naga_Lama" progres 1.x yang kaya, simpan barisnya ke salinan
sama <salinan.json>  : pastikan baris itu belum berubah sedikit pun
hapus_cadangan       : kosongkan game_progress (tersisa progres 1.x)
cabut_sesi           : hapus semua sesi (token kedaluwarsa)
"""
import json
import sqlite3
import sys
import time

db = sqlite3.connect(sys.argv[1], timeout=10)
aksi = sys.argv[2]


def baris():
    return list(db.execute("SELECT id, name, email, state, version, updated_at FROM players WHERE name='Naga_Lama'").fetchone())


if aksi == "kaya":
    st = json.loads(baris()[3])
    now = int(time.time())
    st.update(level=9, xp=37, hp=88, max_hp=110, gold=4321, bank=1500, bank_day=now // 86400, x=20, y=25, fx=20.4375, fz=25.8125, yaw=1.2345678901,
              inventory=[{"id": "ramuan", "qty": 7}, {"id": "belati", "qty": 1}], storage=[{"id": "ramuan", "qty": 3}],
              hero="penyihir", allies=["ksatria"], party=["ksatria"], ally_hp={"ksatria": 21}, soldiers=6, soldiers_rest=2,
              soldier_level=3, hero_levels={"ksatria": 2}, house=True, story=4, wins=57, talent={"tubuh_baja": 1},
              reputation={"penjaga_toko": {"p": 4, "t": now - 5000, "l": 4}},
              visited=["desa_awal"], hutan={"wave": 1, "kills": 12, "briefed": True}, energy_used=15,
              chests={"desa_1": now - 100}, broken={"desa_awal|tong|3|4": now - 5}, friends=["Teman1"],
              ledger=[{"at": now - 900, "kind": "bank", "note": "Menabung", "gold": -1500}],
              look={"made": True, "hair": "rambut_panjang", "height": 2, "hair_color": "#3a5ac8"})
    db.execute("UPDATE players SET state=? WHERE name='Naga_Lama'", (json.dumps(st),))
    db.commit()
    json.dump(baris(), open(sys.argv[3], "w"))
elif aksi == "sama":
    if baris() != json.load(open(sys.argv[3])):
        sys.exit("GAGAL: data server lama berubah saat pindahan")
    print("  ok   data server lama tidak berubah sedikit pun (baris players dibandingkan utuh)")
elif aksi == "hapus_cadangan":
    db.execute("DELETE FROM game_progress")
    db.commit()
elif aksi == "cabut_sesi":
    db.execute("DELETE FROM sessions")
    db.commit()

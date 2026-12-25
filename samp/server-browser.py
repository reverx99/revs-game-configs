#!/usr/bin/python3
"""SA-MP / open.mp server browser for Linux. Double-click a server to join it (via launch.sh).

The list comes from the public API api.open.mp. Unofficial; not affiliated with SA-MP or open.mp.
Needs PySide6. The interface is Turkish on a Turkish system, English otherwise.
"""
import json, os, re, socket, struct, subprocess, sys, threading, time, urllib.request
from PySide6.QtCore import Qt, QLocale, QObject, QSettings, Signal
from PySide6.QtWidgets import *

LAUNCH = os.path.join(os.path.dirname(os.path.realpath(__file__)), "launch.sh")
TR = QLocale.system().language() == QLocale.Turkish

def L(tr, en): return tr if TR else en

API = "https://api.open.mp/servers"

class Sinyal(QObject):
    liste = Signal(object, str)
    ping = Signal(str, str)
    bitti = Signal()

class Sayi(QTableWidgetItem):
    def __lt__(self, o): return self.data(Qt.UserRole) < o.data(Qt.UserRole)

def turk(e): return bool(re.search(r"t[uü]rk|\btr\b", f"{e.get('la','')} {e.get('hn','')}", re.I))

def olc(adres):
    try:
        h, p = adres.rsplit(":", 1); ip = socket.gethostbyname(h)
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            s.settimeout(3); t = time.time()
            s.sendto(b"SAMP" + socket.inet_aton(ip) + struct.pack("<H", int(p)) + b"i", (ip, int(p)))
            s.recv(2048); return f"{int((time.time()-t)*1000)} ms"
    except Exception: return L("cevap yok", "no answer")

class Pencere(QWidget):
    def __init__(s):
        super().__init__(); s.setWindowTitle(L("SA-MP Sunucuları", "SA-MP Servers")); s.resize(1000, 640)
        s.ayar = QSettings("samp-linux-browser", "browser"); s.hepsi = []; s.sin = Sinyal()
        s.ad = QLineEdit(s.ayar.value("ad", "")); s.ad.setPlaceholderText(L("Takma ad", "Nickname")); s.ad.setMaxLength(20)
        s.ara = QLineEdit(); s.ara.setPlaceholderText(L("Sunucu ara", "Search servers"))
        s.tr = QCheckBox("Türkçe"); s.tr.setVisible(TR); s.dolu = QCheckBox(L("Boşları gizle", "Hide empty")); s.dolu.setChecked(True)
        s.mod = QCheckBox(L("CLEO modları", "CLEO mods")); s.mod.setChecked(s.ayar.value("mod", "1") == "1"); s.yen = QPushButton(L("Yenile", "Refresh")); s.bag = QPushButton(L("Bağlan", "Join"))
        ust = QHBoxLayout()
        for w in (QLabel(L("Ad:", "Name:")), s.ad, s.ara, s.tr, s.dolu, s.mod, s.yen, s.bag): ust.addWidget(w)
        s.t = QTableWidget(0, 6); s.t.setHorizontalHeaderLabels(L(["Sunucu", "Oyuncu", "Dil", "Sürüm", "Parola", "Adres"], ["Server", "Players", "Language", "Version", "Password", "Address"]))
        s.t.setSelectionBehavior(QTableWidget.SelectRows); s.t.setSelectionMode(QTableWidget.SingleSelection)
        s.t.setEditTriggers(QTableWidget.NoEditTriggers); s.t.verticalHeader().hide()
        s.t.horizontalHeader().setSectionResizeMode(0, QHeaderView.Stretch)
        for i, g in ((1, 90), (2, 130), (3, 130), (4, 60), (5, 170)): s.t.setColumnWidth(i, g)
        s.durum = QLabel(); k = QVBoxLayout(s); k.addLayout(ust); k.addWidget(s.t); k.addWidget(s.durum)
        s.ara.textChanged.connect(s.ciz); s.tr.toggled.connect(s.ciz); s.dolu.toggled.connect(s.ciz)
        s.yen.clicked.connect(s.cek); s.bag.clicked.connect(s.baglan)
        s.t.cellDoubleClicked.connect(lambda *_: s.baglan()); s.t.itemSelectionChanged.connect(s.secildi)
        s.sin.liste.connect(s.geldi); s.sin.bitti.connect(s.donus)
        s.sin.ping.connect(lambda a, p: a == s.adres() and s.durum.setText(f"{a}  ping: {p}"))
        s.cek()
    def cek(s):
        s.yen.setEnabled(False); s.durum.setText(L("Liste alınıyor…", "Loading list…"))
        def f():
            try:
                r = urllib.request.Request(API, headers={"User-Agent": "samp-linux-browser"})
                s.sin.liste.emit(json.load(urllib.request.urlopen(r, timeout=20)), "")
            except Exception as e: s.sin.liste.emit(None, str(e))
        threading.Thread(target=f, daemon=True).start()
    def geldi(s, l, hata):
        s.yen.setEnabled(True)
        if l is None: s.durum.setText(L("Liste alınamadı: ", "Could not load the list: ") + hata); return
        s.hepsi = [e for e in l if re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9.-]*:\d{1,5}", str(e.get("ip", "")))]; s.ciz()
    def ciz(s, *_):
        a = s.ara.text().lower()
        l = [e for e in s.hepsi if (not s.tr.isChecked() or turk(e)) and (not s.dolu.isChecked() or e.get("pc", 0) > 0)
             and a in f"{e.get('hn','')} {e.get('gm','')} {e['ip']}".lower()]
        s.t.setSortingEnabled(False); s.t.setRowCount(len(l))
        for i, e in enumerate(l):
            n = Sayi(f"{e.get('pc',0)}/{e.get('pm',0)}"); n.setData(Qt.UserRole, int(e.get("pc", 0)))
            for j, w in enumerate((QTableWidgetItem(" ".join(str(e.get("hn", "")).split())), n, QTableWidgetItem(str(e.get("la", "")).strip()),
                                   QTableWidgetItem(str(e.get("vn", ""))), QTableWidgetItem(L("var", "yes") if e.get("pa") else ""), QTableWidgetItem(e["ip"]))):
                s.t.setItem(i, j, w)
        s.t.setSortingEnabled(True); s.t.sortItems(1, Qt.DescendingOrder)
        s.durum.setText(f"{len(l)} {L('sunucu', 'servers')}, {sum(e.get('pc',0) for e in l)} {L('oyuncu', 'players')}")
    def adres(s):
        r = s.t.currentRow(); return s.t.item(r, 5).text() if r >= 0 and s.t.item(r, 5) else ""
    def secildi(s):
        a = s.adres()
        if a: threading.Thread(target=lambda: s.sin.ping.emit(a, olc(a)), daemon=True).start()
    def klasor(s):
        """Folder with gta_sa.exe and samp.exe; asked once, then remembered."""
        tamam = lambda k: bool(k) and all(os.path.isfile(os.path.join(k, f)) for f in ("gta_sa.exe", "samp.exe"))
        k = os.environ.get("SAMP_DIR") or s.ayar.value("klasor", "")
        while not tamam(k):
            k = QFileDialog.getExistingDirectory(s, L("gta_sa.exe ve samp.exe olan klasörü seç", "Select the folder with gta_sa.exe and samp.exe"))
            if not k: return ""
        s.ayar.setValue("klasor", k); return k
    def baglan(s):
        a, ad = s.adres(), s.ad.text().strip()
        if not a: s.durum.setText(L("Önce bir sunucu seç.", "Select a server first.")); return
        if not re.fullmatch(r"[A-Za-z0-9_\[\]()$@.=]{3,20}", ad):
            QMessageBox.warning(s, L("Takma ad", "Nickname"), L("Takma ad 3-20 karakter olmalı; Türkçe harf ve boşluk olmaz. RP sunucuları Ad_Soyad ister.", "3-20 characters: letters, digits and _ [ ] ( ) $ @ . = only. Roleplay servers usually want First_Last.")); return
        r = s.t.currentRow(); k = s.klasor()
        if not k: return
        arg = [LAUNCH, a, ad]
        if "DL" in s.t.item(r, 3).text() and QMessageBox.question(s, L("Sürüm", "Version"), L("Bu sunucu 0.3.DL istiyor, sende 0.3.7 var. Yine de denensin mi?", "This server needs the 0.3.DL client, this tool starts 0.3.7. Try anyway?")) != QMessageBox.Yes: return
        if s.t.item(r, 4).text():
            p, ok = QInputDialog.getText(s, L("Parola", "Password"), L("Sunucu parolası:", "Server password:"), QLineEdit.Password)
            if not ok: return
            if p: arg.append(p)
        s.ayar.setValue("ad", ad); s.ayar.setValue("mod", "1" if s.mod.isChecked() else "0"); ortam = dict(os.environ, NO_CLEO="0" if s.mod.isChecked() else "1", SAMP_DIR=k); s.hide(); QApplication.setQuitOnLastWindowClosed(False)
        def f():
            try: subprocess.run(arg, env=ortam, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            finally: s.sin.bitti.emit()
        threading.Thread(target=f, daemon=True).start()
    def donus(s): QApplication.setQuitOnLastWindowClosed(True); s.show()

if __name__ == "__main__":
    u = QApplication(sys.argv); p = Pencere(); p.show(); sys.exit(u.exec())

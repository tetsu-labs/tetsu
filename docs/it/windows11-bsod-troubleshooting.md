# Windows 11 クリーンインストール・BSOD障害対応記録

## 実機構成（会話中の確認時点）
- ASUS TUF B450M-PRO GAMING（WMICで特定）
- RAM 64GB、2666MHz（BIOS表示）
- GeForce GTX（詳細型番未確認）、玄人志向400W電源
- C: SUNEAST SE900NVG3 2TB、健康100%、2230時間、41℃、書込313GB
- F: CSSD-M2B02TPG2VN 2TB、健康99%、7825時間、31℃、書込19336GB、PCIe 3.0 x2接続
- D/E: Seagate ST4000DM004 4TB各1台、正常表示、7849/7853時間、41/44℃

## 実施済み・観察結果
- M.2 SSDの位置を確認。TUF GAMINGロゴ付きI/OカバーはSSDカバーではない。
- `wmic baseboard get manufacturer,product,version` で機種確認。WMICがない場合はPowerShellの `Get-CimInstance Win32_BaseBoard`。
- DiskPartの `list disk` / `list volume` で物理ディスクとボリュームを区別。
- CMOSクリア後BIOSに入れる状態を確認。Windows 11のUSB起動、対象SSDの再フォーマットを経てクリーンインストール完了。
- インストール中に黒画面が複数回発生。USBを抜いて再開した場面、約12分待って再開した場面あり。
- クリーンインストール後もBSODが再発。原因未確定。

## 再インストール時の手順
1. データを別媒体へバックアップし、対象外ディスクを電源断後に取り外す。
2. Microsoft公式メディア作成ツール等で起動USBを作成。ISOの単純コピーでは不可。
3. ASUS BIOSのF8ブートメニューからUEFI付きUSBを選択。Windows 11ではUEFI/GPT、CSM無効を基本とする。TPM 2.0、Secure Boot対応も確認。
4. インストーラーで対象ディスクを容量・型番で照合し、完全消去してよい場合のみ対象パーティションを削除して未割り当て領域へインストール。自動作成に任せる。通常のNTFSデータ領域は既定4096バイト、SSDはクイックフォーマットで十分。
5. 初回再起動後はWindows Boot Managerから起動。更新中は不用意に強制終了しない。

## BSOD切り分け（未実施の推奨手順）
1. イベントビューアのWindowsログ→システムでBugCheck 1001、Kernel-Power 41、EventLog 6008、WHEA-Loggerを確認。41/6008は異常終了の記録であり原因そのものではない。停止コードと発生時刻を記録。
2. `C:\Windows\Minidump` のダンプをWinDbgの `!analyze -v` で解析。ダンプがなければ小メモリダンプ設定とページファイルを確認。
3. MemTest86公式サイト（https://www.memtest86.com/）から起動USBを作成しUEFI起動、標準4パスを実行。64GBでは数時間以上かかり得る。エラー0が目標。エラーがあればDOCP/XMP無効・定格設定、1枚ずつ・スロット変更でRAM、スロット、メモリコントローラーを切り分ける。エラーだけでRAM故障確定とはしない。
4. GPUはHWiNFOで温度・ファン、OCCT等でGPU/VRAM負荷時の描画異常やクラッシュを確認。異常時は中止。ドライバ、電源、冷却も切り分ける。
5. ストレージはCrystalDiskInfoのSMARTを継続確認。HDDの05/C5/C6、NVMeのCritical Warning・Media/Data Integrity Errors等を確認。正常表示でも故障を否定できない。
6. 電源・配線・温度・BIOS設定を確認し、必要なら既知正常部品との交換試験。BIOS更新は安定した電源と正しい機種用ファイルで実施。

## 判断上の注意
RAM/GPUにはSSDのような一般的な残寿命%指標はない。SMART健康度も故障までの残り時間ではない。クリーンインストール後の再発だけではハードウェア故障を確定できない。過去回答の寿命年数やTBW推定は未検証のため採用しない。診断結果・停止コードは未取得。写真のシリアル番号などは保存対象外。

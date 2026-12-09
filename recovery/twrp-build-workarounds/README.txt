Recovery derlemesini TWRP 12.1 minimal manifestiyle tamamlamak i�in gereken uyarlamalar:
- sysfs_gpu SELinux t�r� eklendi.
- Android 12.1 libbinder.arm32.map dosyas�ndan kaynakta tan�m� olmayan �� d��a aktar�m kald�r�ld�.
- Recovery ramdisk rsync ad�m�nda root/vendor kopyas� d��land�; bu hedefte recovery/vendor dizini zaten olu�turuldu�u i�in �ak��ma yarat�yordu.
- Minimal manifestte bulunmayan, recovery hedefi d���ndaki test mod�lleri i�in bo� Soong defaults tan�mlar� eklendi.

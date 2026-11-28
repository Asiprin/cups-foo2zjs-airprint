#!/bin/sh

if [ ! -s /config/printers.conf ] && [ -f /etc/cups/printers.conf.default ]; then
  cp /etc/cups/printers.conf.default /config/printers.conf
fi

if [ ! -f /config/ppd/HP_LaserJet_CP_1025.ppd ] && [ -f /etc/cups/ppd.default/HP_LaserJet_CP_1025.ppd ]; then
  mkdir -p /config/ppd
  cp /etc/cups/ppd.default/HP_LaserJet_CP_1025.ppd /config/ppd/HP_LaserJet_CP_1025.ppd
fi

if [ -f /etc/cups/cupsd.conf ]; then
  sed -i 's/Allow localhost/Allow all/g' /etc/cups/cupsd.conf
fi


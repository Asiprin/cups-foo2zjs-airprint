FROM alpine:3.20.10

ENV TZ=Asia/Shanghai

RUN apk add --no-cache \
      avahi \
      build-base \
      cups \
      cups-client \
      cups-dev \
      cups-filters \
      cups-libs \
      cups-pdf \
      dbus \
      ghostscript \
      gcompat \
      hplip \
      inotify-tools \
      perl \
      python3 \
      splix \
      tzdata \
      wget

RUN mkdir -p /tmp/foo2zjs \
    && wget -qO /tmp/foo2zjs/foo2zjs.tar.gz \
       https://github.com/koenkooi/foo2zjs/archive/refs/heads/master.tar.gz \
    && tar -xzf /tmp/foo2zjs/foo2zjs.tar.gz -C /tmp/foo2zjs \
    && make -C /tmp/foo2zjs/foo2zjs-master \
    && make -C /tmp/foo2zjs/foo2zjs-master install \
    && rm -rf /tmp/foo2zjs

COPY context/root/ /root/
COPY context/init-printers.sh /etc/cups/init-printers.sh
COPY context/defaults/printers.conf /etc/cups/printers.conf.default
COPY context/defaults/ppd/HP_LaserJet_CP_1025.ppd /etc/cups/ppd.default/HP_LaserJet_CP_1025.ppd

RUN chmod +x /root/* /etc/cups/init-printers.sh \
    && sed -i 's/Listen localhost:631/Listen 0.0.0.0:631/' /etc/cups/cupsd.conf \
    && sed -i 's/Browsing Off/Browsing On/' /etc/cups/cupsd.conf \
    && sed -i 's/IdleExitTimeout/#IdleExitTimeout/' /etc/cups/cupsd.conf \
    && sed -i 's/enable-dbus=no/enable-dbus=yes/' /etc/avahi/avahi-daemon.conf \
    && printf '%s\n' \
       'ServerAlias *' \
       'DefaultEncryption Never' \
       'ReadyPaperSizes A4,TA4,4X6FULL,T4X6FULL,2L,T2L,A6,A5,B5,L,TL,INDEX5,8x10,T8x10,4X7,T4X7,Postcard,TPostcard,ENV10,EnvDL,ENVC6,Letter,Legal' \
       'DefaultPaperSize A4' \
       >> /etc/cups/cupsd.conf

VOLUME ["/config"]
EXPOSE 631
CMD ["/root/run_cups.sh"]


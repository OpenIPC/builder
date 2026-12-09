#!/bin/sh

if [ -e /usr/share/openipc/gpio.conf ]; then
        . /usr/share/openipc/gpio.conf
fi


[ -z $button ] && echo "GPIO pin for resetd is not set" | logger -t resetd && exit

# Counter for button press until reset
count=0

# prepare the pin
if [ ! -d /sys/class/gpio/gpio${button} ]; then
	echo "${button}" > /sys/class/gpio/export
	echo "in" > /sys/class/gpio/gpio${button}/direction
fi

# A pin that cannot be read (e.g. taken by a driver) must not count as pressed.
if [ ! -r /sys/class/gpio/gpio${button}/value ]; then
	echo "GPIO${button} is not available, resetd disabled" | logger -t resetd
	exit 1
fi

# continuously monitor current value of reset switch
while [ true ]; do
	# On the C213 the button pin (PA18) is the T23 default sensor reset:
	# tx-isp-t23 (vendor, closed) makes it an output driven high when it
	# probes, behind gpiolib's back (sysfs still says "in"), and it then
	# reads 1 for ever. Make it an input again on every pass.
	echo in > /sys/class/gpio/gpio${button}/direction 2>/dev/null
	v=; read -r v 2>/dev/null < /sys/class/gpio/gpio${button}/value
	if [ "$v" != 0 ]; then
		count=0
	else
		count=$((count+1))
		# 20 counts =~ 5 seconds @ 0.25 sleep intervals
		if [ $count -eq 20 ]; then
			#echo 'SET WIFI' | logger -t resetd
			#fw_setenv wlanssid WIFI
			#fw_setenv wlanpass 12345678
			for a in $(seq 10) ; do (gpio toggle ${led1} ; sleep 0.3 ; gpio toggle ${led1} ; sleep 0.3) ; done >/dev/null 2>&1
			echo 'RESETTING FIRMWARE' | logger -t resetd
			firstboot
		fi
	fi
	# Shell builtins only (echo, read): nothing forks in the loop but sleep.
	sleep 0.25
done

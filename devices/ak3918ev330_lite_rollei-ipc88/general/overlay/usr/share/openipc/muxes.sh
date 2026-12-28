#!/bin/sh

### home the head, then point it at the middle ###
# There are no end switches and a stepper has no idea where it is after a power
# cut, so this runs on every boot: each axis over its whole travel to one stop
# and back to the other, then out to the middle. Same moves as the vendor
# firmware makes when it has no saved position: pan 350 degrees, middle at 170;
# tilt 55 degrees, middle at 15. One gpio-motors step is 8 of the 4096
# half-steps in a turn: 498 and 242 steps, 78 and 21 steps.
# In the background, so the boot does not wait for it (about 30 s), with what
# gpio-motors says and the outcome in syslog under "ptz".
head_home() {
	if gpio-motors 498 0 2 && gpio-motors -498 0 2 && gpio-motors 242 0 2 &&
		gpio-motors 0 78 2 && gpio-motors 0 -78 2 && gpio-motors 0 21 2; then
		echo "homed, head in the middle"
	else
		echo "homing failed: head position unknown"
	fi
}
head_home 2>&1 | logger -t ptz &

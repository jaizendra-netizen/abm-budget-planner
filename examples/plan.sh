#!/bin/sh
# A worked example: two audiences in two regions.
bin/abm-budget floor --ad-sets 4
bin/abm-budget week --daily 50
bin/abm-budget ads --daily 50 --cpc 8 --clicks 2
bin/abm-budget result --revenue 100000 --spend 20000 --other 5000
bin/abm-budget audience --members 450 --rows 1200

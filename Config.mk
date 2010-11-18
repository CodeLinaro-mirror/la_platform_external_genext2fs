# $(1): src directory
# $(2): output file
# $(3): label (if any)
# $(4): if true, add journal
# $(5): num_block
# $(6): block_size
# $(7): extra inodes
# $(8): max online resize limit
# $(9): fs size bytes per inode (not size of each inode)
define build-userimage-ext2-target
	@mkdir -p $(dir $(2))
	$(hide) if [ $(6) -gt 1023 ]; then block_size=$(6); else block_size=1024; fi; \
	num_blocks=`du -sk $(1) | tail -n1 | awk '{print $$1;}'`;\
	if [ $$num_blocks -lt 20480 ]; then extra_blocks=12288; \
	else extra_blocks=20480; fi ; \
	num_blocks=`expr \( $$num_blocks + $$extra_blocks \) \* 1024 / $$block_size` ; \
	if [ $(7) ]; then extra_inodes=$(7); else extra_inodes=500; fi; \
	num_inodes=`find $(1) | wc -l` ; num_inodes=`expr $$num_inodes + $$extra_inodes`; \
	if [ $(5) ]; then num_blocks=$(5); fi; \
	if [ $(8) ]; then max_online_resize=$(8); else max_online_resize=0; fi; \
	if [ $(9) ]; then bytes_per_inode=$(9); else bytes_per_inode=-1; fi; \
	echo "Generating "$(2)" - block_size="$$block_size", num_blocks="$$num_blocks", max_online_resize="$$max_online_resize;\
	$(MKEXT2IMG) -a -t -S -d $(1) -R $$max_online_resize -b $$num_blocks -s $$block_size -N $$num_inodes -i $$bytes_per_inode -m 0 $(2)
	$(if $(strip $(3)),\
		$(hide) $(TUNE2FS) -L $(strip $(3)) $(2))
	$(if $(strip $(4)),\
		$(hide) $(TUNE2FS) -j $(2))
	$(TUNE2FS) -C 1 -o journal_data_writeback -O extents,uninit_bg,dir_index $(2)
	$(E2FSCK) -fyDC0 $(2) ; [ $$? -lt 4 ]
endef

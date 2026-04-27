set top_proj_dir "/root/MLCAD26-Contest-Scripts-Benchmarks"
set design_name "aes_cipher_top"

source ${top_proj_dir}/evaluation/validity_check/OpenROAD_utils.tcl
source ${top_proj_dir}/evaluation/${design_name}/lib_setup.tcl

read_def ${top_proj_dir}/evaluation/aes_cipher_top_baseline_evaluation/${design_name}_baseline.def
read_verilog ${top_proj_dir}/evaluation/aes_cipher_top_baseline_evaluation/${design_name}_baseline.v
read_sdc ${top_proj_dir}/benchmarks/${design_name}/${design_name}.sdc

write_node_and_net_files \
  ${top_proj_dir}/evaluation/aes_cipher_top_baseline_evaluation/node.csv \
  ${top_proj_dir}/evaluation/aes_cipher_top_baseline_evaluation/nets.csv

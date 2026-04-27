set top_proj_dir "$::env(TOP_PROJ_DIR)"
set design_name "$::env(DESIGN_NAME)"
set folder "$::env(FOLDER_NAME)"

source ${top_proj_dir}/evaluation/validity_check/OpenROAD_utils.tcl
source ${top_proj_dir}/evaluation/${design_name}/lib_setup.tcl

read_def ${top_proj_dir}/evaluation/${folder}/${design_name}_baseline.def
read_verilog ${top_proj_dir}/evaluation/${folder}/${design_name}_baseline.v
read_sdc ${top_proj_dir}/benchmarks/${design_name}/${design_name}.sdc

write_node_and_net_files \
  ${top_proj_dir}/evaluation/${folder}/node.csv \
  ${top_proj_dir}/evaluation/${folder}/nets.csv

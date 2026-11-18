# TFLint settings for Dockyard. Run from each part folder:
#   tflint --init --config "$(git rev-parse --show-toplevel)/.tflint.hcl"
#   tflint --recursive --config "$(git rev-parse --show-toplevel)/.tflint.hcl"

config {
  call_module_type = "local"
}

plugin "terraform" {
  enabled = true
  preset  = "all"
}

plugin "aws" {
  enabled = true
  version = "0.49.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}

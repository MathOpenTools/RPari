# SPDX-License-Identifier: GPL-2.0-or-later
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero
# Project-specific make settings and targets (the repo owns this file).
# The Makefile (managed by the template) includes it first, so any
# *_CMD set here replaces the default for KIND=r; set it empty
# to mark a target as not applicable. Extra targets: add "## help".
#
# Example:
# DOCS_CMD := uv run mkdocs build
# data: ## Download the input data
# 	uv run python -m rpari.data

# lintr, as the template does, and REUSE 3.3 (CON-COD-001-R031).
LINT_CMD = $(R) 'l <- lintr::lint_package(); print(l); \
           quit(status = length(l) > 0)' && uvx reuse lint -q

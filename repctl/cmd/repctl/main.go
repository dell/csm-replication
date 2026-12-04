// Copyright © 2021-2026 Dell Inc. or its subsidiaries. All Rights Reserved.
//
// This software contains the intellectual property of Dell Inc.
// or is licensed to Dell Inc. from third parties. Use of this software
// and the intellectual property contained therein is expressly limited to the
// terms and conditions of the License Agreement under which it is provided by or
// on behalf of Dell Inc. or its subsidiaries.

// Package main implements the repctl entrypoint.
package main

import (
	"os"

	csmlog "github.com/dell/csmlog"

	"github.com/dell/csm-replication/repctl/pkg/cmd"
	"github.com/dell/csm-replication/repctl/pkg/config"
	"github.com/dell/csm-replication/repctl/pkg/k8s"
	"github.com/dell/csm-replication/repctl/pkg/metadata"
	"github.com/spf13/cobra"
	"github.com/spf13/viper"
)

func init() {
	csmlog.SetFormat("text")
}

func setupRepctlCommand() *cobra.Command {
	repctl := &cobra.Command{
		Use:        "repctl",
		Short:      "repctl is CLI tool for managing replication in Kubernetes (DEPRECATED)",
		Long:       "DEPRECATION NOTICE:\n  repctl is deprecated as of CSM v1.19.0 and remains supported through CSM v1.21.\n  All replication management functionality has moved to 'dellctl replication' (alias: 'dellctl repl').\n  Both binaries remain built, tested, and released through CSM v1.21.\n  Maintenance during CSM v1.19-v1.21 is limited to bug and security fixes.\n  Retirement is a separately approved follow-up after CSM v1.21.\n\nrepctl is CLI tool for managing replication in Kubernetes",
		Version:    "v1.16.0",
		Deprecated: "and remains supported through CSM v1.21. Use 'dellctl replication' (alias: 'dellctl repl') instead; retirement is separately approved after CSM v1.21.",
		PersistentPreRun: func(_ *cobra.Command, _ []string) {
			metadata.Init(viper.GetString(config.ReplicationPrefix))
		},
	}

	// Init global flags
	repctl.PersistentFlags().StringSlice("clusters", []string{""}, "remote cluster id")
	_ = viper.BindPFlag(config.Clusters, repctl.PersistentFlags().Lookup("clusters"))

	repctl.PersistentFlags().String("driver", "", "name of the driver")
	_ = viper.BindPFlag(config.Driver, repctl.PersistentFlags().Lookup("driver"))

	repctl.PersistentFlags().String("rg", "", "replication group name")
	_ = viper.BindPFlag(config.ReplicationGroup, repctl.PersistentFlags().Lookup("rg"))

	repctl.PersistentFlags().String("prefix", "replication.storage.dell.com", "prefix for replication (default is replication.storage.dell.com)")
	_ = viper.BindPFlag(config.ReplicationPrefix, repctl.PersistentFlags().Lookup("prefix"))

	repctl.PersistentFlags().BoolP("verbose", "l", false, "enables verbosity and debug output")
	_ = viper.BindPFlag(config.Verbose, repctl.PersistentFlags().Lookup("verbose"))

	// Add highest level commands
	repctl.AddCommand(cmd.GetListCommand())
	repctl.AddCommand(cmd.GetClusterCommand())
	repctl.AddCommand(cmd.GetCreateCommand())
	repctl.AddCommand(cmd.GetFailoverCommand())
	repctl.AddCommand(cmd.GetFailbackCommand())
	repctl.AddCommand(cmd.GetReprotectCommand())
	repctl.AddCommand(cmd.GetSwapCommand())
	repctl.AddCommand(cmd.GetExecCommand())
	repctl.AddCommand(cmd.GetEditCommand())
	repctl.AddCommand(cmd.GetMigrateCommand())
	repctl.AddCommand(cmd.GetSnapshotCommand(&k8s.MultiClusterConfigurator{}))

	return repctl
}

var getRepctlCommandExecFunction = func(repctl *cobra.Command) error {
	return repctl.Execute()
}
var osExit = os.Exit

func main() {
	repctl := setupRepctlCommand()

	err := getRepctlCommandExecFunction(repctl)
	if err != nil {
		csmlog.Fatalf("repctl: error: %s\n", err.Error())
	}
	osExit(0)
}

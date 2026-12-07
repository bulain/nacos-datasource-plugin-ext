/*
 * Nacos 2.5.3 -> 3.2.3 升级脚本（SQL Server）
 * 执行前请先备份数据库，脚本只需执行一次。
 */

/******************************************/
/* 1. 删除 3.2.3 已移除的索引，并释放待变更列的索引依赖 */
/******************************************/
DROP INDEX idx_configinfo_1 ON config_info;
DROP INDEX idx_configinfo_2 ON config_info;
DROP INDEX idx_configinfo_3 ON config_info;

DROP INDEX idx_hisconfiginfo_1 ON his_config_info;
DROP INDEX idx_hisconfiginfo_2 ON his_config_info;
DROP INDEX idx_hisconfiginfo_3 ON his_config_info;

ALTER TABLE config_info DROP CONSTRAINT uk_configinfo_1;
ALTER TABLE group_capacity DROP CONSTRAINT uk_groupcapacity_1;
ALTER TABLE tenant_capacity DROP CONSTRAINT uk_tenantcapacity_1;

ALTER TABLE config_info_gray DROP CONSTRAINT uk_configinfogray_1;
DROP INDEX idx_configinfogray_1 ON config_info_gray;
DROP INDEX idx_configinfogray_2 ON config_info_gray;

/******************************************/
/* 2. 删除 gmt_create/gmt_modified 旧默认值约束 */
/******************************************/
DECLARE @dropDefaultSql nvarchar(max) = N'';
SELECT @dropDefaultSql = @dropDefaultSql
    + N'ALTER TABLE ' + QUOTENAME(OBJECT_SCHEMA_NAME(dc.parent_object_id)) + N'.'
    + QUOTENAME(OBJECT_NAME(dc.parent_object_id))
    + N' DROP CONSTRAINT ' + QUOTENAME(dc.name) + N';' + NCHAR(10)
FROM sys.default_constraints dc
JOIN sys.columns c
    ON c.object_id = dc.parent_object_id
    AND c.column_id = dc.parent_column_id
WHERE dc.parent_object_id IN (OBJECT_ID('config_info'), OBJECT_ID('config_info_gray'),
                              OBJECT_ID('group_capacity'), OBJECT_ID('tenant_capacity'),
                              OBJECT_ID('his_config_info'))
  AND c.name IN ('gmt_create', 'gmt_modified');
IF @dropDefaultSql <> N'' EXEC sp_executesql @dropDefaultSql;

/******************************************/
/* 3. 字段类型、长度、可空性对齐 3.2.3 */
/******************************************/
ALTER TABLE config_info ALTER COLUMN group_id varchar(128) NULL;
ALTER TABLE config_info ALTER COLUMN content nvarchar(max) NOT NULL;
ALTER TABLE config_info ALTER COLUMN src_user nvarchar(max) NULL;
ALTER TABLE config_info ALTER COLUMN c_schema nvarchar(max) NULL;

-- data_id 由 nvarchar 转换为 varchar，若存在当前排序规则无法表示的字符需先人工处理
ALTER TABLE config_info_gray ALTER COLUMN data_id varchar(255) NOT NULL;
ALTER TABLE config_info_gray ALTER COLUMN content nvarchar(max) NOT NULL;
ALTER TABLE config_info_gray ALTER COLUMN src_user nvarchar(max) NULL;
ALTER TABLE config_info_gray ALTER COLUMN gray_rule nvarchar(max) NOT NULL;

ALTER TABLE his_config_info ALTER COLUMN content nvarchar(max) NOT NULL;
ALTER TABLE his_config_info ALTER COLUMN src_user nvarchar(max) NULL;
ALTER TABLE his_config_info ALTER COLUMN ext_info nvarchar(max) NULL;

ALTER TABLE group_capacity ALTER COLUMN group_id varchar(128) NOT NULL;
ALTER TABLE group_capacity ALTER COLUMN quota int NOT NULL;
ALTER TABLE group_capacity ALTER COLUMN usage int NOT NULL;
ALTER TABLE group_capacity ALTER COLUMN max_size int NOT NULL;
ALTER TABLE group_capacity ALTER COLUMN max_aggr_count int NOT NULL;
ALTER TABLE group_capacity ALTER COLUMN max_aggr_size int NOT NULL;
ALTER TABLE group_capacity ALTER COLUMN max_history_count int NOT NULL;
ALTER TABLE group_capacity ALTER COLUMN gmt_create datetime NOT NULL;
ALTER TABLE group_capacity ALTER COLUMN gmt_modified datetime NOT NULL;

ALTER TABLE tenant_capacity ALTER COLUMN tenant_id varchar(128) NOT NULL;
ALTER TABLE tenant_capacity ALTER COLUMN quota int NOT NULL;
ALTER TABLE tenant_capacity ALTER COLUMN usage int NOT NULL;
ALTER TABLE tenant_capacity ALTER COLUMN max_size int NOT NULL;
ALTER TABLE tenant_capacity ALTER COLUMN max_aggr_count int NOT NULL;
ALTER TABLE tenant_capacity ALTER COLUMN max_aggr_size int NOT NULL;
ALTER TABLE tenant_capacity ALTER COLUMN max_history_count int NOT NULL;
ALTER TABLE tenant_capacity ALTER COLUMN gmt_create datetime NOT NULL;
ALTER TABLE tenant_capacity ALTER COLUMN gmt_modified datetime NOT NULL;

/******************************************/
/* 4. 重建 gmt_create/gmt_modified 默认值 */
/******************************************/
ALTER TABLE config_info ADD CONSTRAINT df_configinfo_gmt_create DEFAULT CURRENT_TIMESTAMP FOR gmt_create;
ALTER TABLE config_info ADD CONSTRAINT df_configinfo_gmt_modified DEFAULT CURRENT_TIMESTAMP FOR gmt_modified;

ALTER TABLE config_info_gray ADD CONSTRAINT df_configinfogray_gmt_create DEFAULT SYSDATETIME() FOR gmt_create;
ALTER TABLE config_info_gray ADD CONSTRAINT df_configinfogray_gmt_modified DEFAULT SYSDATETIME() FOR gmt_modified;

ALTER TABLE group_capacity ADD CONSTRAINT df_groupcapacity_gmt_create DEFAULT CURRENT_TIMESTAMP FOR gmt_create;
ALTER TABLE group_capacity ADD CONSTRAINT df_groupcapacity_gmt_modified DEFAULT CURRENT_TIMESTAMP FOR gmt_modified;

ALTER TABLE tenant_capacity ADD CONSTRAINT df_tenantcapacity_gmt_create DEFAULT CURRENT_TIMESTAMP FOR gmt_create;
ALTER TABLE tenant_capacity ADD CONSTRAINT df_tenantcapacity_gmt_modified DEFAULT CURRENT_TIMESTAMP FOR gmt_modified;

ALTER TABLE his_config_info ADD CONSTRAINT df_hisconfiginfo_gmt_create DEFAULT CURRENT_TIMESTAMP FOR gmt_create;
ALTER TABLE his_config_info ADD CONSTRAINT df_hisconfiginfo_gmt_modified DEFAULT CURRENT_TIMESTAMP FOR gmt_modified;

/******************************************/
/* 5. 重建唯一约束与 config_info_gray、his_config_info 索引 */
/******************************************/
ALTER TABLE config_info ADD CONSTRAINT uk_configinfo_1 UNIQUE (data_id,group_id,tenant_id);
ALTER TABLE group_capacity ADD CONSTRAINT uk_groupcapacity_1 UNIQUE (group_id);
ALTER TABLE tenant_capacity ADD CONSTRAINT uk_tenantcapacity_1 UNIQUE (tenant_id);

CREATE UNIQUE INDEX uk_configinfogray_1 ON config_info_gray(data_id,group_id,tenant_id,gray_name);
CREATE INDEX idx_configinfogray_2 ON config_info_gray(data_id,gmt_modified);
CREATE INDEX idx_configinfogray_3 ON config_info_gray(gmt_modified);

CREATE INDEX idx_hisconfiginfo_1 ON his_config_info(gmt_create);
CREATE INDEX idx_hisconfiginfo_2 ON his_config_info(gmt_modified);
CREATE INDEX idx_hisconfiginfo_3 ON his_config_info(data_id);

/******************************************/
/*   表名称 = pipeline_execution   */
/******************************************/
CREATE TABLE pipeline_execution (
  execution_id  varchar(64)   NOT NULL,
  resource_type varchar(32)   NOT NULL,
  resource_name nvarchar(256) NOT NULL,
  namespace_id  varchar(128),
  version       varchar(64),
  status        varchar(32)   NOT NULL,
  pipeline      nvarchar(max) NOT NULL,
  create_time   bigint        NOT NULL,
  update_time   bigint        NOT NULL,
  constraint pk_pipelineexecution_1 PRIMARY KEY (execution_id)
);

/******************************************/
/*   表名称 = ai_resource   */
/******************************************/
CREATE TABLE ai_resource (
  id bigint NOT NULL identity,
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  name nvarchar(256) NOT NULL,
  type varchar(32) NOT NULL,
  c_desc nvarchar(2048),
  status varchar(32),
  namespace_id varchar(128) NOT NULL DEFAULT '',
  biz_tags nvarchar(1024),
  ext nvarchar(max),
  c_from varchar(256) NOT NULL DEFAULT 'local',
  version_info nvarchar(max),
  meta_version bigint NOT NULL DEFAULT 1,
  scope varchar(16) NOT NULL DEFAULT 'PRIVATE',
  owner nvarchar(128) NOT NULL DEFAULT '',
  download_count bigint NOT NULL DEFAULT 0,
  constraint pk_airesource_1 PRIMARY KEY (id),
  constraint uk_airesource_1 UNIQUE (namespace_id,name,type,c_from)
);
CREATE INDEX idx_airesource_1 ON ai_resource(name);
CREATE INDEX idx_airesource_2 ON ai_resource(type);
CREATE INDEX idx_airesource_3 ON ai_resource(gmt_modified);

/******************************************/
/*   表名称 = ai_resource_version   */
/******************************************/
CREATE TABLE ai_resource_version (
  id bigint NOT NULL identity,
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  type varchar(32) NOT NULL,
  author nvarchar(128),
  name nvarchar(256) NOT NULL,
  c_desc nvarchar(2048),
  status varchar(32) NOT NULL,
  version varchar(64) NOT NULL,
  namespace_id varchar(128) NOT NULL DEFAULT '',
  storage nvarchar(max),
  publish_pipeline_info nvarchar(max),
  download_count bigint NOT NULL DEFAULT 0,
  constraint pk_airesourceversion_1 PRIMARY KEY (id),
  constraint uk_airesourceversion_1 UNIQUE (namespace_id,name,type,version)
);
CREATE INDEX idx_airesourceversion_1 ON ai_resource_version(name);
CREATE INDEX idx_airesourceversion_2 ON ai_resource_version(status);
CREATE INDEX idx_airesourceversion_3 ON ai_resource_version(gmt_modified);

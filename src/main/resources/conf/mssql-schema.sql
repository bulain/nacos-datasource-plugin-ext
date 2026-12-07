/*
 * Copyright 1999-2024 Bulain.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = config_info   */
/******************************************/
CREATE TABLE config_info (
  id bigint NOT NULL identity,
  data_id nvarchar(255) NOT NULL,
  group_id varchar(128),
  content nvarchar(max) NOT NULL,
  md5 varchar(32),
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  src_user nvarchar(max),
  src_ip varchar(50),
  app_name nvarchar(128),
  tenant_id varchar(128) default '',
  c_desc nvarchar(256),
  c_use varchar(64),
  effect varchar(64),
  type varchar(64),
  c_schema nvarchar(max),
  encrypted_data_key varchar(1024) default '',
  constraint pk_configinfo_1 PRIMARY KEY (id),
  constraint uk_configinfo_1 UNIQUE (data_id,group_id,tenant_id)
);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = config_info_gray   */
/******************************************/
CREATE TABLE config_info_gray (
  id                 bigint       NOT NULL identity,
  data_id            varchar(255) NOT NULL,
  group_id           varchar(128) NOT NULL,
  content            nvarchar(max) NOT NULL,
  md5                varchar(32)           default NULL,
  src_user           nvarchar(max),
  src_ip             varchar(100),
  gmt_create         datetime2(3) not null DEFAULT SYSDATETIME(),
  gmt_modified       datetime2(3) not null DEFAULT SYSDATETIME(),
  app_name           nvarchar(128),
  tenant_id          varchar(128)          default '',
  gray_name          nvarchar(128) NOT NULL,
  gray_rule          nvarchar(max) NOT NULL,
  encrypted_data_key varchar(256)          default '',
  PRIMARY KEY (id)
);
CREATE UNIQUE INDEX uk_configinfogray_1 ON config_info_gray(data_id,group_id,tenant_id,gray_name);
CREATE INDEX idx_configinfogray_2 ON config_info_gray(data_id,gmt_modified);
CREATE INDEX idx_configinfogray_3 ON config_info_gray(gmt_modified);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = config_tags_relation   */
/******************************************/
CREATE TABLE config_tags_relation (
  id bigint NOT NULL,
  tag_name nvarchar(128) NOT NULL,
  tag_type varchar(64),
  data_id nvarchar(255) NOT NULL,
  group_id varchar(128) NOT NULL,
  tenant_id varchar(128) DEFAULT '',
  nid bigint NOT NULL identity,
  constraint pk_configtagrelation_1 PRIMARY KEY (nid),
  constraint uk_configtagrelation_1 UNIQUE (id, tag_name, tag_type)
);

CREATE INDEX idx_configtagsrelation_1 ON config_tags_relation(tenant_id);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = group_capacity   */
/******************************************/
CREATE TABLE group_capacity (
  id bigint NOT NULL identity,
  group_id varchar(128) NOT NULL DEFAULT '',
  quota int NOT NULL DEFAULT 0,
  usage int NOT NULL DEFAULT 0,
  max_size int NOT NULL DEFAULT 0,
  max_aggr_count int NOT NULL DEFAULT 0,
  max_aggr_size int NOT NULL DEFAULT 0,
  max_history_count int NOT NULL DEFAULT 0,
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  constraint pk_groupcapacity_1 PRIMARY KEY (id),
  constraint uk_groupcapacity_1 UNIQUE (group_id)
);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = his_config_info   */
/******************************************/
CREATE TABLE his_config_info (
  id bigint NOT NULL,
  nid bigint NOT NULL identity,
  data_id nvarchar(255) NOT NULL,
  group_id varchar(128) NOT NULL,
  app_name nvarchar(128),
  content nvarchar(max) NOT NULL,
  md5 varchar(32),
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  src_user nvarchar(max),
  src_ip varchar(50),
  op_type char(10),
  tenant_id varchar(128) default '',
  encrypted_data_key varchar(1024) default '',
  publish_type varchar(50) default 'formal',
  gray_name varchar(50) default NULL,
  ext_info nvarchar(max) default NULL,
  constraint pk_hisconfiginfo_1 PRIMARY KEY (nid)
);

CREATE INDEX idx_hisconfiginfo_1 ON his_config_info(gmt_create);
CREATE INDEX idx_hisconfiginfo_2 ON his_config_info(gmt_modified);
CREATE INDEX idx_hisconfiginfo_3 ON his_config_info(data_id);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = tenant_capacity   */
/******************************************/
CREATE TABLE tenant_capacity (
  id bigint NOT NULL identity,
  tenant_id varchar(128) NOT NULL DEFAULT '',
  quota int NOT NULL DEFAULT 0,
  usage int NOT NULL DEFAULT 0,
  max_size int NOT NULL DEFAULT 0,
  max_aggr_count int NOT NULL DEFAULT 0,
  max_aggr_size int NOT NULL DEFAULT 0,
  max_history_count int NOT NULL DEFAULT 0,
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  constraint pk_tenantcapacity_1 PRIMARY KEY (id),
  constraint uk_tenantcapacity_1 UNIQUE (tenant_id)
);

CREATE TABLE tenant_info (
  id bigint NOT NULL identity,
  kp varchar(128) NOT NULL,
  tenant_id varchar(128)  DEFAULT '',
  tenant_name nvarchar(128)  DEFAULT '',
  tenant_desc nvarchar(256),
  create_source varchar(32),
  gmt_create bigint NOT NULL,
  gmt_modified bigint NOT NULL,
  constraint pk_tenantinfo_1 PRIMARY KEY (id),
  constraint uk_tenantinfo_1 UNIQUE (kp,tenant_id)
);
CREATE INDEX idx_tenantinfo_1 ON tenant_info(tenant_id);

CREATE TABLE users (
	username varchar(50) NOT NULL,
	password varchar(500) NOT NULL,
	enabled smallint NOT NULL DEFAULT 1,
	constraint pk_users_1 PRIMARY KEY (username)
);

CREATE TABLE roles (
	username varchar(50) NOT NULL,
	role varchar(50) NOT NULL,
	constraint uk_roles_1 UNIQUE (username,role)
);

CREATE TABLE permissions (
    role varchar(50) NOT NULL,
    resource nvarchar(512) NOT NULL,
    action varchar(8) NOT NULL,
    constraint uk_permissions_1 UNIQUE (role,resource,action)
);

/******************************************/
/*   数据库全名 = nacos_config   */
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
/*   数据库全名 = nacos_config   */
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
/*   数据库全名 = nacos_config   */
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

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_search_document   */
/******************************************/
CREATE TABLE ai_resource_search_document (
  id bigint NOT NULL identity,
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  namespace_id varchar(128) NOT NULL DEFAULT '',
  resource_type varchar(32) NOT NULL,
  resource_name nvarchar(256) NOT NULL,
  resource_version varchar(64) NOT NULL,
  display_name nvarchar(256) NOT NULL,
  c_desc nvarchar(2048),
  tags nvarchar(max),
  capabilities nvarchar(max),
  representative_queries nvarchar(max),
  metadata nvarchar(max),
  source_digest varchar(64) NOT NULL,
  status varchar(32) NOT NULL,
  generate_mode varchar(32) NOT NULL,
  constraint pk_airesourcesearchdocument_1 PRIMARY KEY (id),
  constraint uk_search_document_resource_version UNIQUE (namespace_id,resource_type,resource_name,resource_version)
);
CREATE INDEX idx_search_document_type_status ON ai_resource_search_document(namespace_id,resource_type,status,resource_name,id);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_search_chunk   */
/******************************************/
CREATE TABLE ai_resource_search_chunk (
  id bigint NOT NULL identity,
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  document_id bigint NOT NULL,
  namespace_id varchar(128) NOT NULL DEFAULT '',
  resource_type varchar(32) NOT NULL,
  resource_name nvarchar(256) NOT NULL,
  resource_version varchar(64) NOT NULL,
  chunk_type varchar(64) NOT NULL,
  chunk_text nvarchar(max) NOT NULL,
  canonical_text nvarchar(max) NOT NULL,
  language varchar(16),
  chunk_hash varchar(64) NOT NULL,
  metadata nvarchar(max),
  status varchar(32) NOT NULL,
  constraint pk_airesourcesearchchunk_1 PRIMARY KEY (id)
);
CREATE INDEX idx_search_chunk_document ON ai_resource_search_chunk(document_id);
CREATE INDEX idx_search_chunk_hash ON ai_resource_search_chunk(chunk_hash);
CREATE INDEX idx_search_chunk_resource ON ai_resource_search_chunk(namespace_id,resource_type,resource_name,resource_version);
CREATE INDEX idx_search_chunk_type_status ON ai_resource_search_chunk(namespace_id,resource_type,status);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_task   */
/******************************************/
CREATE TABLE ai_resource_task (
  task_key varchar(64) NOT NULL,
  namespace_id varchar(128) NOT NULL DEFAULT '',
  task_type varchar(64) NOT NULL,
  task_stage varchar(32) NOT NULL,
  status varchar(16) NOT NULL,
  task_payload nvarchar(max) NOT NULL,
  task_result nvarchar(max),
  retry_count int NOT NULL DEFAULT 0,
  revision bigint NOT NULL DEFAULT 1,
  lease_token bigint NOT NULL DEFAULT 0,
  next_execute_at bigint NOT NULL,
  lease_expire_at bigint,
  last_error nvarchar(2000),
  gmt_create datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gmt_modified datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  constraint pk_airesourcetask_1 PRIMARY KEY (task_key)
);
CREATE INDEX idx_ai_resource_task_due ON ai_resource_task(task_type,status,next_execute_at);
CREATE INDEX idx_ai_resource_task_lease ON ai_resource_task(task_type,status,lease_expire_at);

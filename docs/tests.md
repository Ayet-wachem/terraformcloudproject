# pg-ansible — Ordre des tests

Tous les tests dans l'ordre, à lancer depuis le **pilote** (`cd ~/pg-ansible`).

---

## Test 0 — Connexion à toutes les machines

```bash
ansible all -m ping
```
✅ Attendu : les 6 cibles répondent `pong`.

---

## Test 1 — Vault : secrets distincts par architecture

```bash
for host in pg-alma-master pg-alma-slave pg-alma-standalone pg-ubuntu-master pg-ubuntu-slave pg-ubuntu-standalone; do
  echo -n "$host : "
  ansible $host -m debug -a "var=pg_postgres_password" 2>/dev/null | grep -o '"pg_postgres_password": "[^"]*"'
done
```
✅ Attendu : HA → `PostgresAdmin2026`, Standalone → `StandalonePg2026`.

---

## Test 2 — Preflight (vérifications préalables)

```bash
ansible-playbook playbooks/preflight.yml --limit ha_alma
```
✅ Attendu : OS/RAM/disque validés, rapport final. Arrêt si un prérequis manque.

---

## Test 3 — Standalone + idempotence

```bash
ansible-playbook playbooks/deploy-standalone.yml --limit standalone
ansible-playbook playbooks/deploy-standalone.yml --limit standalone
```
✅ Attendu : `changed=0` au 2e passage (idempotence).

---

## Test 4 — Déploiement complet via site.yml (playbook maître)

```bash
ansible-playbook playbooks/site.yml --limit ha_alma
```
✅ Attendu : enchaîne preflight → postgresql → replication → repmgr → keepalived → validation, `failed=0`.

> Prérequis : toutes les VMs du groupe allumées (`ansible all -m ping` d'abord).

---

## Test 5 — État du cluster repmgr

```bash
ssh ansible@172.16.50.180 "sudo -u postgres /usr/pgsql-17/bin/repmgr -f /etc/repmgr/17/repmgr.conf cluster show"
```
✅ Attendu : master `primary running`, slave `standby running`, sans `!`.

---

## Test 6 — Réplication streaming

```bash
ssh ansible@172.16.50.180 "sudo -u postgres psql -c 'CREATE TABLE t_test(id int); INSERT INTO t_test VALUES(42);'"
ssh ansible@172.16.50.181 "sudo -u postgres psql -tAc 'SELECT * FROM t_test;'"
ssh ansible@172.16.50.180 "sudo -u postgres psql -x -c 'SELECT application_name, state FROM pg_stat_replication;'"
```
✅ Attendu : slave renvoie `42` ; `application_name = pg-alma-slave`, `state = streaming`.

---

## Test 7 — VIP (Keepalived)

```bash
ping -c2 172.16.50.190
ssh ansible@172.16.50.180 "ip a show enp0s8 | grep 172.16.50.190"
```
✅ Attendu : la VIP répond et est montée sur le master.

---

## Test 8 — Failover AUTOMATIQUE (test clé)

```bash
# 1. repmgrd actif sur les 2 noeuds
for ip in 180 181; do echo -n ".$ip: "; ssh ansible@172.16.50.$ip "sudo systemctl is-active repmgr-17"; done

# 2. ETEINDRE la VM pg-alma-master dans VirtualBox (Machine -> Fermer -> Extinction)

# 3. Confirmer la panne
ping -c3 172.16.50.180        # attendu : 100% packet loss

# 4. Observer le failover
sleep 45
ssh ansible@172.16.50.181 "sudo journalctl -u repmgr-17 --no-pager | tail -20"

# 5. Verifier la promotion
ssh ansible@172.16.50.181 "sudo -u postgres psql -tAc 'SELECT pg_is_in_recovery();'"
```
✅ Attendu : `STANDBY PROMOTE successful` dans les logs, puis `f` (slave devenu master).

> Après le test : rallumer la VM master, puis
> `ansible-playbook playbooks/deploy-replication.yml --limit ha_alma`
> `ansible-playbook playbooks/deploy-repmgr.yml --limit ha_alma`

---

## Test 9 — Validation post-déploiement

```bash
ansible-playbook playbooks/validate-cluster.yml --limit ha_alma
ssh ansible@172.16.50.180 "sudo cat /var/log/pg-validation-report.txt"
```
✅ Attendu : rapport complet (service, connexion, rôle, réplication, VIP).

---

## Test 10 — Version configurable (PostgreSQL 16)

```bash
# Sur une VM SANS PG deja installe (sinon conflit de port 5432)
ansible-playbook playbooks/deploy-standalone.yml --limit pg-alma-standalone -e pg_version=16
ssh ansible@172.16.50.182 "sudo -u postgres psql -tAc 'SHOW server_version;'"
```
✅ Attendu : version `16.x`.
⚠️ Si PG17 occupe deja le port 5432 sur la VM, arreter PG17 d'abord.

---

## Test 11 — Air-gapped (installation sans Internet)

```bash
# Isoler la cible
ssh ansible@172.16.50.182 "sudo ip route del default"
ssh ansible@172.16.50.182 "ping -c2 8.8.8.8 || echo ISOLE"
# Installer depuis le depot local uniquement
ansible-playbook playbooks/deploy-standalone.yml --limit pg-alma-standalone -e pg_install_mode=airgap
# Verifier
ssh ansible@172.16.50.182 "sudo -u postgres psql -tAc 'SELECT version();'"
```
✅ Attendu : PostgreSQL installe alors que la machine n'a pas Internet.

---

## Test 12 — Multi-OS (le meme sur Ubuntu)

```bash
# Deployer le cluster Ubuntu
ansible-playbook playbooks/site.yml --limit ha_ubuntu
# Verifier (chemins Ubuntu differents)
ssh ansible@172.16.50.185 "sudo -u postgres /usr/lib/postgresql/17/bin/repmgr -f /etc/postgresql/17/main/repmgr.conf cluster show"
```
✅ Attendu : cluster Ubuntu identique (master primary + slave standby).

---

## Test 13 — Cycle reset → reconstruction (reproductibilité)

```bash
# 1. Detruire
ansible-playbook playbooks/reset.yml --limit ha_alma
# 2. Reinitialiser le cluster PostgreSQL
ssh ansible@172.16.50.180 "sudo /usr/pgsql-17/bin/postgresql-17-setup initdb"
# 3. Tout reconstruire en une commande
ansible-playbook playbooks/site.yml --limit ha_alma
# 4. Verifier
ssh ansible@172.16.50.180 "sudo -u postgres /usr/pgsql-17/bin/repmgr -f /etc/repmgr/17/repmgr.conf cluster show"
```
✅ Attendu : cluster reconstruit sain, sans intervention manuelle.

---

## Récapitulatif des objectifs testés

| Test | Objectif CDC |
|------|--------------|
| 1 | OBJ-9 (Vault) |
| 2 | OBJ-1 (preflight) |
| 3 | OBJ-3 (standalone) + idempotence |
| 4 | OBJ-12 (site.yml, orchestration) |
| 5 | OBJ-6 (repmgr) |
| 6 | OBJ-5 (réplication) |
| 7 | OBJ-7 (VIP Keepalived) |
| 8 | OBJ-6 (failover automatique) |
| 9 | OBJ-8 (validation) |
| 10 | OBJ-2 (version configurable) |
| 11 | OBJ-11 (air-gapped) |
| 12 | OBJ-10 (multi-OS) |
| 13 | reproductibilité (reset + site) |

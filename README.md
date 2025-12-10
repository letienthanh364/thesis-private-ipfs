# Private IPFS Cluster for NEBULA / DFL

This repo provides a ready-to-run **private IPFS network** using Docker.

## Requirements

- Docker
- Docker Compose (or `docker compose` v2)
- Internet access (first time only, to pull `ipfs/kubo` image)

## How to run

## Running the private swarm

Each container has a fixed identity stored under `data/ipfs-node-*`, reads the shared
`swarm.key` directly from the repo root (`./swarm.key`), and has a hard-coded bootstrap
list that targets the other two nodes via their Docker hostnames (`node-1`, `node-2`,
`node-3`). The bootstrap list is injected through the `BOOTSTRAP_PEERS` environment
variable, so every daemon only dials the peers you explicitly allow.

Start the three-node network with:

```bash
docker compose up --build
```

That command mounts the swarm key, applies the private-network config, injects the
static bootstrap addresses, and finally starts `ipfs daemon` inside each container.
Check connectivity with:

```bash
docker exec -it ipfs-node-1 ipfs swarm peers
```

To change peer IDs or add more nodes, update the corresponding `data/ipfs-node-*`
directories (or replace them with fresh `ipfs init` outputs) and edit the
`BOOTSTRAP_PEERS` entries in `docker-compose.yml` to reference the new IDs/hostnames.

## Testing data replication

1. Add data on one node and capture the CID:

   ```bash
   docker exec ipfs-node-1 sh -c 'echo "hello from node1" > /tmp/test.txt && ipfs add -Q /tmp/test.txt'
   ```

2. Immediately announce that CID to the private DHT so other peers can fetch it:

   ```bash
   docker exec ipfs-node-1 ipfs routing provide <CID>
   ```

   (This replaces the deprecated `ipfs dht provide` command.)

3. Retrieve the CID from another node:

   ```bash
   docker exec ipfs-node-2 ipfs cat <CID>
   ```

The boot script already forces each node into `dhtserver` mode and re-announces all CIDs
every 5 seconds, so even if you skip step 2 the data will still propagate shortly; the
explicit `ipfs routing provide` makes it immediate.

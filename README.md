# VRS

This is a fork of [readme](https://github.com/ga4gh/vrs-python). The aim is to provide a single
docker compose file that handles everything, rather than relying on a combination of
docker compose python on the host environment. Hopefully this will simplify the workflow for initial
experimentation with VRS.

In building this I also identified an issue with the suggested installation due to biocommons
making a previously available file unavailable for automatic download.

## Installation

The [readme](https://github.com/ga4gh/vrs-python/blob/main/README.md) for the `vrs-python`
project describes both manual installation and a cleaner path using `docker`. Their suggestion is to
`pip install 'ga4gh.vrs[extras]'` against the system python, and then use `docker compose` for the
remaining tools. I prefer to let `docker compose` handle _everything_, so have extended the supplied
`docker-compose.yml` to include a fourth service to install the `ga4gh.vrs` dependency and expose a
jupyter server to work with.

**Docker Services**

`docker compose` manages the following:

1. `seqrepo`: a run-and-done service that `rsync`s a large amount of variant data to a volume on your disk.
   This is data is queried by
2. `seqrepo-rest-service`: provides an API for querying the dataset fetched in 1. For more info about
   `biocommons.seqrepo` visit [their README](https://github.com/biocommons/biocommons.seqrepo).
3. `uta`: a postgres database of transcripts, also from biocommons: see
   [their README](https://github.com/biocommons/uta)
4. `jupyter`: a jupyter server on `localhost:8888` with the `ga4gh.vrs` python package and access to the
   two services listed above.

**Steps**:

1. Clone [the repo](https://github.com/hlud6646/vrs/tree/docker-compose) noting that we are on the `docker-compose` branch.
2. If you are already running something on port 5432 you will need to edit the host port of the `uta`
   service, changing `5432:5432` to `<any free port>:5432`. This is in `docker-compose.yml`.
3. Download `uta_20241220.pgd.gz` from
   `https://dl.biocommons.org/uta/uta_20241220.pgd.gz` in a browser (the server
   requires human verification and blocks automated downloads) and place it in
   the root of the cloned repo. This file is ~340MB and is gitignored.
4. `cd vrs`
   - `docker compose up` to view logs as they are emitted **or**
   - `docker compose up -d` if you want to reclaim the terminal window.
5. Wait for the `seqrepo` service to exit. This service is a run-and-done container that `rsync`s \~15gB
   against which the `seqrepo-rest-service` queries. The first run will be slow, as `rsync` downloads all
   the data. You can check the size of the volume as it grows with
   `docker run --rm -v vrs-python_seqrepo_vol:/data alpine du -sh /data `
6. Once the `rsync` completes and the other services are running, you can check them:
   - To test the `seqrepo-rest-service` service run
     `curl http://localhost:5000/seqrepo/1/sequence/refseq:NM_000551.3`
   - To test the `uta` service run
     `psql -XAt postgres://anonymous@localhost:5432/uta -c 'select count(*) from uta_20241220.transcript'`
     Remember to change the port in the URL here if you remapped it in step 2 above.
   - To test that the `vrs` service (the jupyter server) run
     `curl http://localhost:8888/api`
7. Finally you can connect to the jupyter server running on `localhost:8888` however you normally would.

## Basic Usage

### Local Notebooks + Data

The `vrs-python/notebooks/` directory on your machine is mounted into the Jupyter container at
`/notebooks`. Files placed there are immediately visible in Jupyter, and notebooks
saved in Jupyter persist back to that directory.

Data files outside of `vrs-python/notebooks/` (e.g. a VCF elsewhere on your machine) won't be
visible. Copy them into `vrs-python/notebooks/`.


## Notebooks

The notebooks in `./notebooks` contain end-to-end examples of building VRS objects. 
In addition to constructions specific to the type of variant in the filename, 
- `2_Substitution.ipynb` also contains a discussion of what SeqRepo and UTA databases are.
- `3_Deletion.ipynb` demonstrates that the same molecular change can be represented in biologically equivalent but semantically different ways, and that the VRS spec provides a normalisation strategy to overcome this.
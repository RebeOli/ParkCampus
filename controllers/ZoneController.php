<?php
class ZoneController {
    private $repository;

    public function __construct($repository) {
        $this->repository = $repository;
    }

    public function index() {
        $zone = $this->repository->getAll();
        ResponseHelper::json($zone);
    }

}
<?php

namespace App\Controller;

use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

class TechnicanController extends AbstractController{
    #[Route('/technican', name:'app_technican_dashboard')]
    public function index(): Response 
    {
        $technican = $this->getUser();

        return $this->render('technican/index.html.twig',[
            'technican'=>$technican,
        ]);
    }
}
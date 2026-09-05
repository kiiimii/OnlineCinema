<?php

namespace App\Controller;

use App\Entity\Film;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

class MovieController extends AbstractController
{
    #[Route('/movie/{id}', name: 'app_movie_show')]
    public function show(Film $film): Response
    {
        // Symfony сама сделала запрос к БД по id и принесла нам объект $film
        return $this->render('movie/show.html.twig', [
            'movie' => $film,
        ]);
    }
}
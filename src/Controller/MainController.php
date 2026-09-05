<?php

namespace App\Controller;

use App\Repository\FilmRepository;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

class MainController extends AbstractController
{
    #[Route('/', name: 'app_main')]
    public function index(FilmRepository $filmRepository): Response
    {
        $newMovies = $filmRepository->findBy([], ['id' => 'DESC'], 4);

        return $this->render('main/index.html.twig', [
            'newMovies' => $newMovies,
        ]);
    }

    #[Route('/afisha', name: 'app_afisha')]
    public function afisha(FilmRepository $filmRepository): Response
    {
        $movies = $filmRepository->findAll();

        return $this->render('main/afisha.html.twig', [
            'movies' => $movies,
        ]);
    }
}